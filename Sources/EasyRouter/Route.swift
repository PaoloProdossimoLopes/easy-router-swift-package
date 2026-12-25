import SwiftUI

/// Protocol that defines a navigable route in the routing system.
///
/// `Route` is the base protocol for creating reusable screens and navigation flows.
/// Each type conforming to this protocol represents a specific application route
/// and defines how its content should be rendered.
///
/// - Note: By default, the route's `id` is the full type name (including module and name).
///   This ensures automatic uniqueness without manual implementation.
///
/// ## Basic Implementation Example
///
/// ```swift
/// struct HomeRoute: Route {
///     func content(router: Router) -> AnyView {
///         AnyView(HomeView(router: router))
///     }
/// }
/// ```
///
/// ## Example with Parameters
///
/// ```swift
/// struct ProfileRoute: Route {
///     let userId: String
///     
///     // The id can be customized to include parameters
///     var id: String {
///         "ProfileRoute-\(userId)"
///     }
///     
///     func content(router: Router) -> AnyView {
///         AnyView(ProfileView(userId: userId, router: router))
///     }
/// }
/// ```
///
/// ## Registering Routes
///
/// ```swift
/// RouterContext { router in
///     ContentView()
/// }
/// .routerRegisterRoute(HomeRoute())
/// .routerRegisterRoute(ProfileRoute(userId: "123"))
/// ```
@available(macOS 14.0, *)
@available(iOS 18.0, *)
public protocol Route: Identifiable {
    /// Unique identifier of the route.
    ///
    /// By default, returns the full type name (`String(describing: Self.self)`).
    /// Can be overridden to create custom identifiers, especially
    /// useful when the route contains dynamic parameters.
    ///
    /// - Important: The `id` must be unique within the router context to avoid
    ///   navigation conflicts.
    var id: String { get }
    
    /// Constructs and returns the visual content of the route.
    ///
    /// This method is called by the routing system when the route needs to be
    /// rendered, whether through push, present, or any other form of navigation.
    ///
    /// - Parameter router: Router instance that can be used for additional
    ///   navigation within the route's content.
    /// - Returns: View wrapped in `AnyView` representing the route's content.
    ///
    /// ## Example
    ///
    /// ```swift
    /// func content(router: Router) -> AnyView {
    ///     AnyView(
    ///         VStack {
    ///             Text("My Screen")
    ///             Button("Next") {
    ///                 router.push(to: NextRoute.id)
    ///             }
    ///         }
    ///     )
    /// }
    /// ```
    @MainActor @ViewBuilder func content(router: Router) -> AnyView
}

@available(macOS 14.0, *)
@available(iOS 18.0, *)
public extension Route {
    /// Default implementation that returns the static type identifier.
    ///
    /// This implementation can be overridden if a custom or dynamic identifier
    /// based on instance properties is needed.
    ///
    /// ## Override Example
    ///
    /// ```swift
    /// struct DetailRoute: Route {
    ///     let itemId: String
    ///     
    ///     var id: String {
    ///         "DetailRoute"
    ///     }
    /// }
    /// ```
    var id: String {
        String(describing: type(of: self))
    }
}
