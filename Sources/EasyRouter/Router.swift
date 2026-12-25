import SwiftUI

/// Central navigation and routing manager for SwiftUI applications.
///
/// `Router` is an observable class that manages all application navigation,
/// including stack navigation (push/pop), modal presentation (sheets and full screen),
/// and advanced operations like route replacement and navigation to the application root.
///
/// ## Overview
///
/// Router supports three main types of navigation:
/// 1. **Stack Navigation**: Using `push`, `pop`, `replace`
/// 2. **Modals (Sheets)**: Using `present` and `dismiss`
/// 3. **Full Screen Covers**: Using `presentFullScreen` and `dismiss`
///
/// ## Key Features
///
/// - **Type-Safe**: Uses the `Route` protocol to ensure type safety
/// - **Observable**: Automatically updates UI when navigation changes
/// - **Hierarchical**: Supports parent/child routers for complex navigation
/// - **Flexible**: Allows navigation with both pre-registered and dynamic routes
///
/// ## Basic Usage Example
///
/// ```swift
/// struct ContentView: View {
///     @Environment(Router.self) private var router
///     
///     var body: some View {
///         VStack {
///             Button("Go to Profile") {
///                 router.push(to: ProfileRoute.id)
///             }
///             
///             Button("Open Modal") {
///                 router.present {
///                     Text("Modal Content")
///                 }
///             }
///         }
///     }
/// }
/// ```
///
/// ## Dynamic Navigation (without pre-registration)
///
/// ```swift
/// // Push with inline view
/// router.push {
///     DetailView()
/// }
///
/// // Push with router access
/// router.push { router in
///     DetailView(onBack: { router.pop() })
/// }
/// ```
///
/// ## Navigation with Registered Routes
///
/// ```swift
/// // Register route in RouterContext
/// RouterContext { router in
///     HomeView()
/// }
/// .routerRegisterRoute(ProfileRoute())
///
/// // Navigate using the id
/// router.push(to: ProfileRoute.id)
/// ```
///
/// - Note: Router uses Swift's `@Observable`, ensuring automatic
///   and efficient UI updates.
@MainActor
@Observable
@available(macOS 14.0, *)
@available(iOS 18.0, *)
open class Router {
    @MainActor struct DeeplinkHandler {
        let openURL: OpenURLAction
        
        func open(_ url: URL) {
            openURL(url)
        }
    }
    
    enum PresentationStyle: String {
        case push
        case sheet
        case fullScreen = "full_screen"
        case replace
        case replaceRoot = "replace_root"
        case replaceAppRoot = "replace_app_root"
        
        init?(rawValue: String?) {
            guard let rawValue else { return nil }
            
            self.init(rawValue: rawValue)
        }
    }
    
    struct Deeplink {
        let scheme: String
        let destinationId: String
        let presentationStyle: PresentationStyle
        
        init?(_ str: String) {
            self.init(URL(string: str))
        }
        
        init?(_ url: URL?) {
            var allDeeplinkSchemes = [String]()
            
            if let urlTypes = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] {
                for urlType in urlTypes {
                    if let schemes = urlType["CFBundleURLSchemes"] as? [String] {
                        allDeeplinkSchemes += schemes
                    }
                }
            }
            
            let allSchemes = Set(allDeeplinkSchemes)
            
            guard let url, let scheme = url.scheme, allSchemes.contains(scheme), let host = url.host(), !host.isEmpty else {
                return nil
            }
            
            self.init(
                scheme: scheme,
                destinationId: host,
                presentationStyle: PresentationStyle(rawValue: url.queryKey("presentation_style")) ?? .push
            )
        }

        init(scheme: String, destinationId: String, presentationStyle: PresentationStyle) {
            self.scheme = scheme
            self.destinationId = destinationId
            self.presentationStyle = presentationStyle
        }
    }
    
    struct PresentRouterAdapter: @MainActor Route {
        let route: any Route
        
        @ViewBuilder func content(router parent: Router) -> AnyView {
            AnyView(
                RouterContext(inheritFrom: parent) { router in
                    route.content(router: router)
                }
            )
        }
    }
    
    private struct DynamicRoute<Content: View>: Route {
        let id: String
        let viewBuilder: (Router) -> Content
        
        init(id: String, @ViewBuilder viewBuilder: @escaping (Router) -> Content) {
            self.id = id
            self.viewBuilder = viewBuilder
        }
        
        @ViewBuilder func content(router: Router) -> AnyView {
            AnyView(viewBuilder(router))
        }
    }
    
    private(set) weak var parent: Router?
    private var deeplinkHandler: DeeplinkHandler?

    var makeDeeplink: (URL?) -> Deeplink? = Deeplink.init
    var makeUuid: () -> UUID = UUID.init
    var makePresentDestination: (any Route) -> RouterDestination = { route in RouterDestination(route: PresentRouterAdapter(route: route)) }

    private(set) var rootRouteId: String?
    private(set) var rootRoute: (any Route)?
    
    /// List of routes registered in the router.
    ///
    /// Stores all routes that can be navigated to using `push(to:)` or `present(_:)`.
    /// Routes are added via `registerRoute(_:)` or automatically during dynamic navigation.
    public private(set) var registeredRoutes = [any Route]()
    
    /// Current navigation stack of the router.
    ///
    /// Ordered array of destinations representing the navigation hierarchy.
    /// Automatically modified by `push`, `pop`, `replace`, and other methods.
    public internal(set) var navigationStackDestination = [RouterDestination]()
    
    /// Currently presented modal sheet destination, if any.
    ///
    /// `nil` when no sheet is active. Modified by `present(_:)` and `dismiss()`.
    public internal(set) var modalSheetDestination: RouterDestination?
    
    /// Currently presented full screen modal destination, if any.
    ///
    /// `nil` when no full screen cover is active. Modified by `presentFullScreen(_:)` and `dismiss()`.
    public internal(set) var modalFullScreenDestination: RouterDestination?
    
    /// Initializes a new Router instance.
    ///
    /// Creates an empty router with no registered routes and no active navigation.
    /// Typically created automatically by `RouterContext`.
    ///
    /// ## RouterContext Usage Example (automatic)
    ///
    /// ```swift
    /// RouterContext { router in
    ///     // router already initialized automatically
    ///     HomeView()
    /// }
    /// ```
    ///
    /// ## Manual Creation Example (for testing)
    ///
    /// ```swift
    /// let router = Router()
    /// router.registerRoute(MockRoute())
    /// router.push(to: MockRoute.id)
    /// XCTAssertEqual(router.navigationStackDestination.count, 1)
    /// ```
    ///
    /// ## Custom Subclass Example
    ///
    /// ```swift
    /// class LoggingRouter: Router {
    ///     override init() {
    ///         super.init()
    ///         print("LoggingRouter initialized")
    ///     }
    /// }
    /// ```
    public init() {
        // default
    }
    
    func inherit(from parent: Router) {
        self.parent = parent
        registeredRoutes += parent.registeredRoutes
    }
    
    func registerRoute(_ route: any Route) {
        if let index = registeredRoutes.firstIndex(where: { $0.id == route.id }) {
            registeredRoutes[index] = route
        } else {
            registeredRoutes.append(route)
        }
    }
    
    func configureDeeplinkHandler(_ handler: DeeplinkHandler) {
        deeplinkHandler = handler
    }
    
    /// Opens a deeplink URL using the system's URL handling mechanism.
    ///
    /// This method converts a deeplink string to a URL and opens it using the
    /// configured deeplink handler. If the URL is invalid, the operation is silently ignored.
    ///
    /// - Parameter deeplink: URL string containing the deeplink to open
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Open a deeplink URL
    /// router.openLink("myapp://profile/123")
    /// ```
    ///
    /// - Note: This method requires a deeplink handler to be configured via
    ///   `configureDeeplinkHandler(_:)` for the operation to succeed.
    open func openLink(_ deeplink: String) {
        openLink(URL(string: deeplink))
    }

    open func openLink(_ deeplink: URL?) {
        guard let deeplink else {
            return
        }

        deeplinkHandler?.open(deeplink)
    }

    /// Opens the app with a deeplink, resetting all navigation state.
    ///
    /// This method performs a complete reset of the navigation state and then
    /// navigates to the deeplink destination. It clears all modals, resets the
    /// parent router, and navigates to the root before processing the deeplink.
    ///
    /// - Parameter url: URL containing the deeplink to navigate to
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Reset app and navigate to deeplink
    /// router.openAppWithDeeplink(URL(string: "myapp://profile")!)
    /// ```
    ///
    /// - Note: This method is typically used when the app is launched from a
    ///   deeplink and you want to ensure a clean navigation state.
    open func openAppWithDeeplink(_ url: URL) {
        var parent: Router? = self

        parent?.resetPresentation()
        
        while parent?.parent != nil {
            parent?.resetPresentation()
            parent = parent?.parent
        }

        parent?.resetPresentation()
        parent?.openDeeplink(url)
    }
    
    /// Opens a deeplink with automatic presentation style detection.
    ///
    /// This method parses a deeplink string and automatically determines the appropriate
    /// presentation style based on the URL's query parameters. If no presentation style
    /// is specified, it defaults to push navigation.
    ///
    /// - Parameter deeplinkUrl: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Basic deeplink (defaults to push)
    /// router.openDeeplink("myapp://profile/123")
    ///
    /// // Deeplink with specific presentation style
    /// router.openDeeplink("myapp://settings?presentation_style=sheet")
    /// ```
    ///
    /// ## Supported Presentation Styles
    ///
    /// - `push` (default): Adds to navigation stack
    /// - `sheet`: Presents as modal sheet
    /// - `full_screen`: Presents as full screen modal
    /// - `replace`: Replaces current navigation stack
    /// - `replace_root`: Replaces root view
    /// - `replace_app_root`: Replaces app root view
    open func openDeeplink(_ deeplinkUrl: String) {
        openDeeplink(URL(string: deeplinkUrl))
    }
    
    /// Opens a deeplink with automatic presentation style detection.
    ///
    /// This method parses a deeplink URL and automatically determines the appropriate
    /// presentation style based on the URL's query parameters. If no presentation style
    /// is specified, it defaults to push navigation.
    ///
    /// - Parameter deeplinkUrl: URL containing the deeplink (can be nil)
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Basic deeplink (defaults to push)
    /// router.openDeeplink(URL(string: "myapp://profile/123"))
    ///
    /// // Deeplink with specific presentation style
    /// router.openDeeplink(URL(string: "myapp://settings?presentation_style=full_screen"))
    /// ```
    ///
    /// ## Supported Presentation Styles
    ///
    /// - `push` (default): Adds to navigation stack
    /// - `sheet`: Presents as modal sheet
    /// - `full_screen`: Presents as full screen modal
    /// - `replace`: Replaces current navigation stack
    /// - `replace_root`: Replaces root view
    /// - `replace_app_root`: Replaces app root view
    ///
    /// - Note: If the URL is nil or invalid, the operation is silently ignored.
    open func openDeeplink(_ deeplinkUrl: URL?) {
        guard let deeplink = makeDeeplink(deeplinkUrl) else { return }

        switch deeplink.presentationStyle {
        case .push:
            push(to: deeplink.destinationId)
        case .sheet:
            present(deeplink.destinationId)
        case .fullScreen:
            presentFullScreen(deeplink.destinationId)
        case .replace:
            replace(with: deeplink.destinationId)
        case .replaceRoot:
            replaceRoot(with: deeplink.destinationId)
        case .replaceAppRoot:
            replaceAppRoot(with: deeplink.destinationId)
        }
    }
    
    /// Navigates to a deeplink destination by adding it to the navigation stack.
    ///
    /// Parses the URL to extract the destination ID and adds it to the navigation stack.
    /// If the URL is invalid or the scheme is not registered, the operation is silently ignored.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Navigate to deeplink destination
    /// router.pushToDeeplink("myapp://profile/123")
    /// ```
    open func pushToDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        push(to: deeplink.destinationId)
    }
    
    /// Navigates to a deeplink destination by adding it to the navigation stack.
    ///
    /// Parses the URL to extract the destination ID and adds it to the navigation stack.
    /// If the URL scheme is not registered, the operation is silently ignored.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Navigate to deeplink destination
    /// router.pushToDeeplink(URL(string: "myapp://profile/123")!)
    /// ```
    open func pushToDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        push(to: deeplink.destinationId)
    }
    
    /// Replaces the current navigation stack with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the entire
    /// navigation stack with that route. Useful for deep linking scenarios
    /// where you want to reset the navigation state.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace current navigation with deeplink destination
    /// router.replaceToDeeplink("myapp://profile")
    /// ```
    open func replaceToDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        replace(with: deeplink.destinationId)
    }
    
    /// Replaces the current navigation stack with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the entire
    /// navigation stack with that route. Useful for deep linking scenarios
    /// where you want to reset the navigation state.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace current navigation with deeplink destination
    /// router.replaceToDeeplink(URL(string: "myapp://profile")!)
    /// ```
    open func replaceToDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        replace(with: deeplink.destinationId)
    }
    
    /// Presents a modal sheet with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and presents it as a modal sheet.
    /// The modal will have its own navigation context and can stack screens internally.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Present modal with deeplink destination
    /// router.presentToDeeplink("myapp://settings")
    /// ```
    open func presentToDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        present(deeplink.destinationId)
    }
    
    /// Presents a modal sheet with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and presents it as a modal sheet.
    /// The modal will have its own navigation context and can stack screens internally.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Present modal with deeplink destination
    /// router.presentToDeeplink(URL(string: "myapp://settings")!)
    /// ```
    open func presentToDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        present(deeplink.destinationId)
    }
    
    /// Presents a full screen modal with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and presents it as a full screen modal.
    /// The modal will completely cover the previous interface, including the status bar.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Present full screen modal with deeplink destination
    /// router.presentFullScreenToDeeplink("myapp://onboarding")
    /// ```
    open func presentFullScreenToDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        presentFullScreen(deeplink.destinationId)
    }
    
    /// Presents a full screen modal with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and presents it as a full screen modal.
    /// The modal will completely cover the previous interface, including the status bar.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Present full screen modal with deeplink destination
    /// router.presentFullScreenToDeeplink(URL(string: "myapp://onboarding")!)
    /// ```
    open func presentFullScreenToDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        presentFullScreen(deeplink.destinationId)
    }
    
    /// Replaces the root view of the current navigation context with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the root view
    /// of the current navigation context. The next time the stack is empty,
    /// this route will be displayed.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace root with deeplink destination
    /// router.replaceRootDeeplink("myapp://home")
    /// ```
    open func replaceRootDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        replaceRoot(with: deeplink.destinationId)
    }
    
    /// Replaces the root view of the current navigation context with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the root view
    /// of the current navigation context. The next time the stack is empty,
    /// this route will be displayed.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace root with deeplink destination
    /// router.replaceRootDeeplink(URL(string: "myapp://home")!)
    /// ```
    open func replaceRootDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        replaceRoot(with: deeplink.destinationId)
    }
    
    /// Replaces the root view of the entire application hierarchy with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the application's
    /// root router with that route. Navigates to the application's root router,
    /// closes all modals, and replaces the root. Ideal for global state changes
    /// like login/logout via deeplink.
    ///
    /// - Parameter deeplink: URL string containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace app root with deeplink destination
    /// router.replaceAppRootDeeplink("myapp://dashboard")
    /// ```
    open func replaceAppRootDeeplink(_ deeplink: String) {
        guard let deeplink = makeDeeplink(URL(string: deeplink)) else { return }

        replaceAppRoot(with: deeplink.destinationId)
    }
    
    /// Replaces the root view of the entire application hierarchy with a deeplink destination.
    ///
    /// Parses the URL to extract the destination ID and replaces the application's
    /// root router with that route. Navigates to the application's root router,
    /// closes all modals, and replaces the root. Ideal for global state changes
    /// like login/logout via deeplink.
    ///
    /// - Parameter url: URL containing the deeplink
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Replace app root with deeplink destination
    /// router.replaceAppRootDeeplink(URL(string: "myapp://dashboard")!)
    /// ```
    open func replaceAppRootDeeplink(_ url: URL) {
        guard let deeplink = makeDeeplink(url) else { return }

        replaceAppRoot(with: deeplink.destinationId)
    }
    
    /// Navigates to a registered route by adding it to the navigation stack.
    ///
    /// Adds a new screen to the navigation stack using the identifier of a
    /// previously registered route. If the route doesn't exist, navigation is silently ignored.
    ///
    /// - Parameter destinationId: Unique identifier of the destination route
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Register the route first
    /// RouterContext { router in
    ///     HomeView()
    /// }
    /// .routerRegisterRoute(SettingsRoute())
    ///
    /// // Then navigate
    /// router.push(to: SettingsRoute.id)
    /// ```
    ///
    /// - Note: The route must have been previously registered in `RouterContext`
    ///   or via `registerRoute(_:)`.
    open func push(to destinationId: String) {
        guard let route = getRegisteredRoute(by: destinationId) else {
            return
        }
        
        navigationStackDestination.append(RouterDestination(route: route))
    }
    
    /// Navigates to a typed route by adding it to the navigation stack.
    ///
    /// Appends the route instance directly to the navigation stack without
    /// registering it. This is the recommended overload for parameterized
    /// routes because the caller passes the route value instead of looking up
    /// an identifier.
    ///
    /// - Parameter route: Route instance that describes the destination screen.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.push(ProfileRoute(userId: "123"))
    /// ```
    open func push<R: Route>(_ route: R) {
        navigationStackDestination.append(RouterDestination(route: route))
    }
    
    /// Navigates to a dynamically created screen with router access.
    ///
    /// Creates and navigates to an inline view without the need to create a `Route` struct.
    /// The view builder receives the router instance, allowing additional navigation.
    ///
    /// - Parameters:
    ///   - id: Optional identifier for the route. If `nil`, a UUID will be automatically generated.
    ///   - view: ViewBuilder that creates the screen content, receiving the router as a parameter.
    ///
    /// ## Basic Example
    ///
    /// ```swift
    /// router.push { router in
    ///     VStack {
    ///         Text("Product Details")
    ///         Button("Go Back") {
    ///             router.pop()
    ///         }
    ///     }
    /// }
    /// ```
    ///
    /// ## Custom ID Example
    ///
    /// ```swift
    /// router.push(id: "product-detail-123") { router in
    ///     ProductDetailView(productId: "123")
    /// }
    /// ```
    ///
    /// - Note: Using custom IDs allows navigating to the same route again
    ///   or performing targeted pop operations using `pop(toLastOccurrence:)`.
    open func push<Content: View>(id: String? = nil, @ViewBuilder view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerRoute(dynamicRoute)
        }
        navigationStackDestination.append(RouterDestination(route: dynamicRoute))
    }
    
    /// Presents a registered route as a modal (sheet).
    ///
    /// Displays a modal screen over the current navigation using SwiftUI's default sheet style.
    /// The modal will have its own navigation context and can stack screens internally.
    ///
    /// - Parameter destinationId: Unique identifier of the route to be presented
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Register the route
    /// RouterContext { router in
    ///     HomeView()
    /// }
    /// .routerRegisterRoute(FilterModalRoute())
    ///
    /// // Present the modal
    /// Button("Filters") {
    ///     router.present(FilterModalRoute.id)
    /// }
    /// ```
    ///
    /// - Note: The modal automatically inherits all routes registered in the parent router,
    ///   allowing complete navigation within the modal context.
    open func present(_ destinationId: String) {
        guard let route = getRegisteredRoute(by: destinationId) else {
            return
        }

        modalSheetDestination = makePresentDestination(route)
    }
    
    /// Presents a typed route as a modal sheet.
    ///
    /// Wraps the route with `makePresentDestination`, giving the modal content
    /// its own child `Router` that inherits the routes registered in this router.
    /// The route is not registered automatically.
    ///
    /// - Parameter route: Route instance that describes the modal content.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.present(CheckoutRoute(cartId: "123"))
    /// ```
    open func present<R: Route>(_ route: R) {
        modalSheetDestination = makePresentDestination(route)
    }
    
    /// Presents a dynamic view as a modal (sheet) with router access.
    ///
    /// Creates and presents an inline modal without the need to create a `Route` struct.
    /// The modal has its own child router that inherits routes from the parent.
    ///
    /// - Parameters:
    ///   - id: Optional identifier for the modal. If `nil`, a UUID will be generated.
    ///   - view: ViewBuilder that creates the modal content, receiving the router as a parameter.
    ///
    /// ## Example with Controls
    ///
    /// ```swift
    /// router.present { router in
    ///     VStack(spacing: 20) {
    ///         Text("Settings")
    ///             .font(.headline)
    ///         
    ///         Toggle("Notifications", isOn: $enableNotifications)
    ///         
    ///         Button("Close") {
    ///             router.dismiss()
    ///         }
    ///     }
    ///     .padding()
    /// }
    /// ```
    ///
    /// ## Example with Internal Navigation
    ///
    /// ```swift
    /// router.present { router in
    ///     NavigationView {
    ///         List {
    ///             Button("View Details") {
    ///                 router.push { Text("Details") }
    ///             }
    ///         }
    ///         .navigationTitle("Menu")
    ///     }
    /// }
    /// ```
    open func present<Content: View>(id: String? = nil, @ViewBuilder view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerRoute(dynamicRoute)
        }
        modalSheetDestination = makePresentDestination(dynamicRoute)
    }
    
    /// Presents a registered route as a full screen modal (full screen cover).
    ///
    /// Similar to `present`, but displays the modal in full screen, completely covering
    /// the previous interface, including the status bar.
    ///
    /// - Parameter destinationId: Unique identifier of the route to be presented
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Useful for onboarding flows or immersive experiences
    /// Button("Tutorial") {
    ///     router.presentFullScreen(OnboardingRoute.id)
    /// }
    /// ```
    ///
    /// - Note: Use full screen cover for important flows that require the user's full
    ///   attention, such as authentication, onboarding, or complex editors.
    open func presentFullScreen(_ destinationId: String) {
        guard let route = getRegisteredRoute(by: destinationId) else {
            return
        }
        
        modalFullScreenDestination = makePresentDestination(route)
    }
    
    /// Presents a typed route as a full screen modal.
    ///
    /// Wraps the route with `makePresentDestination`, giving the modal content
    /// its own child `Router` that inherits the routes registered in this router.
    /// The route is not registered automatically.
    ///
    /// - Parameter route: Route instance that describes the full screen content.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.presentFullScreen(OnboardingRoute(step: 1))
    /// ```
    open func presentFullScreen<R: Route>(_ route: R) {
        modalFullScreenDestination = makePresentDestination(route)
    }
    
    /// Presents a dynamic view as a full screen modal with router access.
    ///
    /// Creates and presents an inline full screen modal, ideal for complete flows
    /// that need their own navigation.
    ///
    /// - Parameters:
    ///   - id: Optional identifier for the modal. If `nil`, a UUID will be generated.
    ///   - view: ViewBuilder that creates the modal content, receiving the router as a parameter.
    ///
    /// ## Login Flow Example
    ///
    /// ```swift
    /// router.presentFullScreen { router in
    ///     LoginFlowView(
    ///         onLoginSuccess: {
    ///             router.dismiss()
    ///             router.replaceAppRoot(with: HomeRoute.id)
    ///         }
    ///     )
    /// }
    /// ```
    open func presentFullScreen<Content: View>(id: String? = nil, @ViewBuilder view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerRoute(dynamicRoute)
        }
        modalFullScreenDestination = makePresentDestination(dynamicRoute)
    }
    
    /// Replaces the entire navigation stack with a single registered route.
    ///
    /// Removes all screens from the navigation stack and adds only the specified route.
    /// Useful for resetting the navigation flow while keeping a single screen.
    ///
    /// - Parameter destinationId: Identifier of the route that will replace the stack
    ///
    /// ## Example
    ///
    /// ```swift
    /// // After completing a multi-step flow, return to the list
    /// Button("Complete") {
    ///     processOrder()
    ///     router.replace(with: OrderListRoute.id)
    /// }
    /// ```
    ///
    /// - Note: Unlike `replaceRoot`, this method keeps the destination screen
    ///   in the navigation stack, not as the root.
    open func replace(with destinationId: String) {
        guard let route = getRegisteredRoute(by: destinationId) else {
            return
        }
        
        navigationStackDestination = [RouterDestination(route: route)]
    }
    
    /// Replaces the entire navigation stack with a typed route.
    ///
    /// Removes all screens from the navigation stack and adds only the given
    /// route instance as the single destination. The route is not registered
    /// automatically.
    ///
    /// - Parameter route: Route instance that will replace the navigation stack.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.replace(with: OrderListRoute(userId: "123"))
    /// ```
    open func replace<R: Route>(with route: R) {
        navigationStackDestination = [RouterDestination(route: route)]
    }
    
    /// Replaces the entire navigation stack with a dynamic view with router access.
    ///
    /// - Parameters:
    ///   - id: Optional identifier for the route. If `nil`, a UUID will be generated.
    ///   - view: ViewBuilder that creates the new screen's content.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.replace { router in
    ///     SuccessView(message: "Operation completed!")
    /// }
    /// ```
    open func replace<Content: View>(id: String? = nil, @ViewBuilder with view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerRoute(dynamicRoute)
        }
        navigationStackDestination = [RouterDestination(route: dynamicRoute)]
    }
    
    /// Replaces the root view of the current navigation context.
    ///
    /// Removes the entire navigation stack and sets a new route as the `RouterContext` root.
    /// The next time the stack is empty, this route will be displayed.
    ///
    /// - Parameter destinationId: Identifier of the route that will become the new root
    ///
    /// ## Example
    ///
    /// ```swift
    /// // After successful login, change root from Login to Home
    /// Button("Sign In") {
    ///     if login(email, password) {
    ///         router.replaceRoot(with: HomeRoute.id)
    ///     }
    /// }
    /// ```
    open func replaceRoot(with destinationId: String) {
        guard getRegisteredRoute(by: destinationId) != nil else {
            return
        }
        
        popToRoot()
        rootRouteId = destinationId
        rootRoute = nil
    }
    
    /// Replaces the root view of the current navigation context with a typed route.
    ///
    /// Removes the entire navigation stack and stores the route instance as the
    /// `RouterContext` root. The route is not registered automatically, and its
    /// `id` must uniquely identify the destination when it carries parameters.
    ///
    /// - Parameter route: Route instance that will become the new root.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.replaceRoot(with: HomeRoute(userId: "123"))
    /// ```
    open func replaceRoot<R: Route>(with route: R) {
        popToRoot()
        rootRouteId = route.id
        rootRoute = route
    }

    open func replaceRoot<Content: View>(id: String? = nil, @ViewBuilder with view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerRoute(dynamicRoute)
        }
        popToRoot()
        rootRouteId = dynamicRoute.id
        rootRoute = dynamicRoute
    }

    /// Replaces the root view of the entire application hierarchy (root router).
    ///
    /// Navigates to the application's root router (ignoring modal routers), closes all
    /// modals along the way, and replaces the root with a new route. Ideal for global
    /// state changes like login/logout.
    ///
    /// - Parameter destinationId: Identifier of the route that will become the new app root
    ///
    /// ## Logout Example
    ///
    /// ```swift
    /// Button("Sign Out") {
    ///     logout()
    ///     router.replaceAppRoot(with: LoginRoute.id)
    /// }
    /// ```
    ///
    /// ## Completed Onboarding Example
    ///
    /// ```swift
    /// Button("Get Started") {
    ///     saveOnboardingCompleted()
    ///     router.replaceAppRoot(with: HomeRoute.id)
    /// }
    /// ```
    ///
    /// - Important: This method traverses the entire router hierarchy to find
    ///   the application's root router, closing all modals in the process.
    open func replaceAppRoot(with destinationId: String) {
        resetPresentation()

        var parent: Router? = self
        while parent?.parent != nil {
            parent?.resetPresentation()
            parent = parent?.parent
        }
        
        parent?.resetPresentation()
        parent?.replaceRoot(with: destinationId)
    }
    
    /// Replaces the root view of the entire application hierarchy with a typed route.
    ///
    /// Navigates to the application's root router (ignoring modal routers), closes all
    /// modals along the way, and stores the given route instance as the root. Ideal for
    /// global state changes like login/logout with parameterized routes.
    ///
    /// - Parameter route: Route instance that will become the new app root.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.replaceAppRoot(with: LoginRoute(redirect: .home))
    /// ```
    ///
    /// - Important: This method traverses the entire router hierarchy to find
    ///   the application's root router, closing all modals in the process.
    open func replaceAppRoot<R: Route>(with route: R) {
        resetPresentation()

        var parent: Router? = self
        while parent?.parent != nil {
            parent?.resetPresentation()
            parent = parent?.parent
        }
        
        parent?.resetPresentation()
        parent?.replaceRoot(with: route)
    }
    
    /// Replaces the application root with a dynamic view with router access.
    ///
    /// - Parameters:
    ///   - id: Optional identifier for the route. If `nil`, a UUID will be generated.
    ///   - view: ViewBuilder that creates the new root's content.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.replaceAppRoot { router in
    ///     MainTabView()
    /// }
    /// ```
    open func replaceAppRoot<Content: View>(id: String? = nil, @ViewBuilder with view: @escaping (Router) -> Content) {
        let dynamicRoute = createDynamicRoute(id: id, view: view)
        if id != nil {
            registerNewRouteIntoAppRoot(dynamicRoute)
        }
        replaceAppRoot(with: dynamicRoute)
    }
    
    /// Closes the current modal (sheet or full screen).
    ///
    /// Closes the modal presented by the parent router. If called within a modal,
    /// closes that modal and returns to the previous context.
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Inside a modal
    /// Button("Close") {
    ///     router.dismiss()
    /// }
    /// ```
    ///
    /// - Note: This method should be called on the modal's router, not the parent router.
    ///   It automatically updates the parent router to close the modal.
    open func dismiss() {
        parent?.modalFullScreenDestination = nil
        parent?.modalSheetDestination = nil
    }
    
    /// Closes all modals in the hierarchy up to the root router.
    ///
    /// Traverses the entire chain of parent routers, closing all modals found.
    /// Useful for completely resetting the modal presentation state of the application.
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Inside a deeply nested modal
    /// Button("Close All") {
    ///     router.dismissAll()
    /// }
    /// ```
    ///
    /// ## Use Case: Critical Error
    ///
    /// ```swift
    /// func handleCriticalError() {
    ///     router.dismissAll()
    ///     router.replaceAppRoot(with: ErrorRoute.id)
    /// }
    /// ```
    open func dismissAll() {
        var parent: Router? = self

        while parent != nil {
            parent?.dismiss()
            parent = parent?.parent
        }
    }
    
    /// Removes the last screen from the navigation stack.
    ///
    /// Equivalent to the swipe-back gesture or the native "Back" button on iOS.
    /// If the stack is empty, nothing happens.
    ///
    /// ## Example
    ///
    /// ```swift
    /// Button("Go Back") {
    ///     router.pop()
    /// }
    /// ```
    ///
    /// - Note: If called when the stack is empty, the operation is silently ignored.
    open func pop() {
        guard !navigationStackDestination.isEmpty else {
            return
        }
        
        navigationStackDestination.removeLast()
    }
    
    /// Removes screens from the stack up to the last occurrence of a specific route.
    ///
    /// Searches for the last occurrence of a route in the stack and removes all screens
    /// after it. Useful for returning to a specific point in complex flows.
    ///
    /// - Parameter destinationId: Identifier of the destination route
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Flow: Home -> Product List -> Product Detail -> Reviews
    /// // Return to Product List, skipping Product Detail
    /// Button("Back to List") {
    ///     router.pop(toLastOccurrence: ProductListRoute.id)
    /// }
    /// ```
    ///
    /// - Note: If the destination route is already the last in the stack, performs a normal `pop()`.
    ///   If the route is not found, nothing happens.
    open func pop(toLastOccurrence destinationId: String) {
        let stack = Array(navigationStackDestination[..<(navigationStackDestination.count - 1)])

        guard let destinationIndex = stack.lastIndex(where: { $0.id == destinationId }) else {
            return
        }
        
        navigationStackDestination = Array(stack[...destinationIndex])
    }
    
    /// Removes screens from the stack up to the first occurrence of a specific route.
    ///
    /// Similar to `pop(toLastOccurrence:)`, but searches for the first occurrence of the route.
    /// Useful when the same route can appear multiple times in the stack.
    ///
    /// - Parameter destinationId: Identifier of the destination route
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Stack: Home -> Details(1) -> Details(2) -> Details(3)
    /// // Return to the first Details
    /// Button("Back to First Details") {
    ///     router.pop(toFirstOccurrence: "Details")
    /// }
    /// ```
    open func pop(toFirstOccurrence destinationId: String) {
        guard let destinationIndex = navigationStackDestination.firstIndex(where: { $0.id == destinationId }) else {
            return
        }
        
        navigationStackDestination = Array(navigationStackDestination[...destinationIndex])
    }
    
    /// Removes all screens from the navigation stack, returning to the root.
    ///
    /// Completely clears the navigation stack, returning to the `RouterContext` root screen.
    ///
    /// ## Example
    ///
    /// ```swift
    /// Button("Back to Start") {
    ///     router.popToRoot()
    /// }
    /// ```
    ///
    /// ## Use Case: Flow Reset
    ///
    /// ```swift
    /// func cancelCheckout() {
    ///     router.popToRoot()
    ///     showMessage("Purchase canceled")
    /// }
    /// ```
    open func popToRoot() {
        navigationStackDestination.removeAll()
    }
    
    /// Returns to the application root by closing all modals and clearing stacks.
    ///
    /// Traverses the entire router hierarchy, closing all modals and clearing
    /// all navigation stacks to return to the application's initial state.
    ///
    /// ## Example
    ///
    /// ```swift
    /// Button("Back to App Start") {
    ///     router.returnToAppRoot()
    /// }
    /// ```
    ///
    /// ## Use Case: Deep Link
    ///
    /// ```swift
    /// func handleDeepLink(url: URL) {
    ///     router.returnToAppRoot()
    ///     navigateToDeepLink(url)
    /// }
    /// ```
    ///
    /// - Note: Unlike `replaceAppRoot`, this method doesn't change the root,
    ///   it only clears all active navigation and modals.
    open func returnToAppRoot() {
        resetPresentation()

        var parent = parent
        while parent != nil {
            parent?.resetPresentation()
            parent = parent?.parent
        }
    }
    
    private func getRegisteredRoute(by id: String) -> (any Route)? {
        registeredRoutes.first(where: { route in route.id == id })
    }
    
    private func registerNewRouteIntoAppRoot(_ route: any Route) {
        var rootRouter: Router? = self

        while rootRouter?.parent != nil {
            rootRouter = rootRouter?.parent
        }

        rootRouter?.registerRoute(route)
    }
    
    private func resetPresentation() {
        dismiss()
        popToRoot()
    }

    private func createDynamicRoute<Content: View>(id: String? = nil, @ViewBuilder view: @escaping (Router) -> Content) -> DynamicRoute<Content> {
        DynamicRoute(id: id ?? makeUuid().uuidString, viewBuilder: view)
    }
}

extension URL {
    var queries: [String: String?] {
        var queries = [String: String?]()
        if let components = URLComponents(url: self, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems {
            for item in queryItems {
                queries[item.name] = item.value
            }
        }
        return queries
    }
    
    func queryKey(_ key: String) -> String? {
        queries[key] ?? nil
    }
}
