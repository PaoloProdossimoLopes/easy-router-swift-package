import SwiftUI

/// Root view that creates and manages the Router navigation context.
///
/// `RouterContext` is the entry point of the routing system. It creates a
/// `Router` instance, configures the `NavigationStack`, and manages the navigation
/// stack, modals, and sheets. Every application using this routing system should
/// start with a `RouterContext`.
///
/// ## Features
///
/// - Creates and manages a `Router` automatically
/// - Configures the `NavigationStack` for stack navigation
/// - Manages sheet presentation (`.sheet`)
/// - Manages full screen modal presentation (`.fullScreenCover`)
/// - Injects the router into the SwiftUI environment for access in descendant views
/// - Supports route inheritance from a parent router (useful for modals)
///
/// ## Basic Example
///
/// ```swift
/// @main
/// struct MyApp: App {
///     var body: some Scene {
///         WindowGroup {
///             RouterContext { router in
///                 HomeView()
///             }
///             .routerRegisterRoute(ProfileRoute())
///             .routerRegisterRoute(SettingsRoute())
///         }
///     }
/// }
/// ```
///
/// ## Example without router access in root view
///
/// ```swift
/// RouterContext {
///     ContentView()
/// }
/// .routerRegisterRoute(LoginRoute())
/// ```
///
/// ## Example with parent router inheritance
///
/// ```swift
/// // Used internally when you call router.present()
/// RouterContext(inheritFrom: parentRouter) { router in
///     ModalContentView()
/// }
/// ```
@available(macOS 14.0, *)
@available(iOS 18.0, *)
public struct RouterContext<Content: View>: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.router) private var environmentRouter

    @State private var router: Router

    private let rootBuilder: (Router) -> Content
    private let parentRouter: Router?
    
    /// Initializes a new navigation context with router access.
    ///
    /// This initializer allows the root view to receive the router instance
    /// as a parameter, enabling immediate navigation without needing to
    /// access it via `@Environment`.
    ///
    /// - Parameters:
    ///   - parent: Optional parent router from which routes will be inherited.
    ///             Primarily used in modal contexts. Default is `nil`.
    ///   - root: ViewBuilder that constructs the root view, receiving the router as a parameter.
    ///
    /// ## Example
    ///
    /// ```swift
    /// RouterContext { router in
    ///     VStack {
    ///         Text("Welcome!")
    ///         Button("Go to Profile") {
    ///             router.push(to: ProfileRoute.id)
    ///         }
    ///     }
    /// }
    /// ```
    public init(router: Router = Router(), inheritFrom parent: Router? = nil, @ViewBuilder root: @escaping (Router) -> Content) {
        self.router = router
        self.rootBuilder = root
        self.parentRouter = parent
    }
    
    /// Initializes a new navigation context without direct router access.
    ///
    /// This initializer is useful when the root view doesn't need immediate
    /// router access. Descendant views can still access the router via `@Environment`.
    ///
    /// - Parameters:
    ///   - parent: Optional parent router from which routes will be inherited. Default is `nil`.
    ///   - root: ViewBuilder that constructs the root view without parameters.
    ///
    /// ## Example
    ///
    /// ```swift
    /// RouterContext {
    ///     TabView {
    ///         HomeView()
    ///             .tabItem { Label("Home", systemImage: "house") }
    ///         ProfileView()
    ///             .tabItem { Label("Profile", systemImage: "person") }
    ///     }
    /// }
    /// ```
    public init(router: Router = Router(), inheritFrom parent: Router? = nil, @ViewBuilder root: @escaping () -> Content) {
        self.router = router
        self.rootBuilder = { _ in root() }
        self.parentRouter = parent
    }

    public var body: some View {
        NavigationStack(path: $router.navigationStackDestination) {
            Group {
                if let rootRoute = router.rootRoute {
                    rootRoute.content(router: router)
                } else if let route = router.registeredRoutes.first(where: { $0.id == router.rootRouteId }) {
                    route.content(router: router)
                } else {
                    rootBuilder(router)
                }
            }
            .navigationDestination(for: RouterDestination.self) { destination in
                destination.route.content(router: router)
            }
            .sheet(item: $router.modalSheetDestination) { modalSheetDestination in
                modalSheetDestination.route.content(router: router)
            }
            #if !os(macOS)
            .fullScreenCover(item: $router.modalFullScreenDestination) { modalFullScreenDestination in
                modalFullScreenDestination.route.content(router: router)
            }
            #endif
            .onAppear {
                router.configureDeeplinkHandler(Router.DeeplinkHandler(openURL: openURL))
                if let parentRouter {
                    router.inherit(from: parentRouter)
                }
            }
        }
        .environment(\.router, router)
        .environment(router)
        .onOpenURL { url in
            if let environmentRouter {
                environmentRouter.openAppWithDeeplink(url)
            } else {
                router.openAppWithDeeplink(url)
            }
        }
    }
    
    /// Inherits registered routes from a parent router.
    ///
    /// This modifier allows the current router to inherit all routes already registered
    /// in a parent router, creating a navigation hierarchy. Useful for scenarios
    /// where you need to access routes from different contexts.
    ///
    /// - Parameter parent: Router from which routes will be inherited
    /// - Returns: The `RouterContext` instance itself for modifier chaining
    ///
    /// ## Example
    ///
    /// ```swift
    /// RouterContext { router in
    ///     NestedNavigationView()
    /// }
    /// .routerInherit(from: parentRouter)
    /// .routerRegisterRoute(NestedRoute())
    /// ```
    ///
    /// - Note: This method is rarely used directly, as the `inheritFrom` parameter
    ///   in the initializer already solves most cases.
    @discardableResult public func routerInherit(from parent: Router) -> Self {
        router.inherit(from: parent)
        return self
    }
    
    /// Registers a route in the context router.
    ///
    /// This modifier allows registering routes that can be navigated to later
    /// using their identifiers. It is the recommended method for registering all
    /// application routes right after creating the `RouterContext`.
    ///
    /// - Parameter route: Instance of a type conforming to the `Route` protocol
    /// - Returns: The `RouterContext` instance itself for modifier chaining
    ///
    /// ## Basic Example
    ///
    /// ```swift
    /// RouterContext { router in
    ///     HomeView()
    /// }
    /// .routerRegisterRoute(ProfileRoute())
    /// .routerRegisterRoute(SettingsRoute())
    /// .routerRegisterRoute(AboutRoute())
    /// ```
    ///
    /// ## Example with Parameterized Routes
    ///
    /// ```swift
    /// struct ProductDetailRoute: Route {
    ///     let productId: String
    ///     
    ///     var id: String { "ProductDetail-\(productId)" }
    ///     
    ///     func content(router: Router) -> AnyView {
    ///         AnyView(ProductDetailView(productId: productId))
    ///     }
    /// }
    ///
    /// // Registering multiple instances of the same route
    /// RouterContext { router in
    ///     ProductListView()
    /// }
    /// .routerRegisterRoute(ProductDetailRoute(productId: "123"))
    /// .routerRegisterRoute(ProductDetailRoute(productId: "456"))
    /// ```
    ///
    /// ## Practical Example in an Application
    ///
    /// ```swift
    /// @main
    /// struct ShoppingApp: App {
    ///     var body: some Scene {
    ///         WindowGroup {
    ///             RouterContext { router in
    ///                 SplashScreenView()
    ///             }
    ///             .routerRegisterRoute(LoginRoute())
    ///             .routerRegisterRoute(SignUpRoute())
    ///             .routerRegisterRoute(HomeRoute())
    ///             .routerRegisterRoute(CartRoute())
    ///             .routerRegisterRoute(CheckoutRoute())
    ///         }
    ///     }
    /// }
    /// ```
    @discardableResult public func routerRegisterRoute(_ route: any Route) -> Self {
        router.registerRoute(route)
        return self
    }
}
