import SwiftUI

/// Extension that adds the `router` property to SwiftUI's environment.
///
/// This extension allows accessing the current `Router` instance through SwiftUI's
/// environment system, facilitating router access from any descendant View
/// without the need to pass it explicitly as a parameter.
///
/// ## How to Use
///
/// ### Accessing the router in the environment
///
/// ```swift
/// struct MyView: View {
///     @Environment(\.router) var router
///     
///     var body: some View {
///         Button("Navigate") {
///             router?.push { Text("New screen") }
///         }
///     }
/// }
/// ```
///
/// ### Direct access via @Environment
///
/// ```swift
/// struct MyView: View {
///     @Environment(Router.self) private var router
///     
///     var body: some View {
///         Button("Navigate") {
///             router.push { Text("New screen") }
///         }
///     }
/// }
/// ```
///
/// - Note: RouterContext automatically injects the router into the environment,
///   so you don't need to configure it manually in most cases.
@available(macOS 14.0, *)
@available(iOS 18.0, *)
public extension EnvironmentValues {
    /// Accesses or sets the current Router instance in SwiftUI's environment.
    ///
    /// The default value is `nil`, and is automatically populated by `RouterContext`
    /// when a navigation hierarchy is established.
    ///
    /// ## Reading Example
    ///
    /// ```swift
    /// @Environment(\.router) var router
    /// 
    /// Button("Go Back") {
    ///     router?.pop()
    /// }
    /// ```
    ///
    /// ## Manual Injection Example (rare)
    ///
    /// ```swift
    /// MyView()
    ///     .environment(\.router, customRouter)
    /// ```
    @MainActor var router: Router? {
        get { self[RouterEnvironmentKey.self] }
        set { self[RouterEnvironmentKey.self] = newValue }
    }

    private struct RouterEnvironmentKey: @MainActor EnvironmentKey {
        @MainActor static let defaultValue: Router? = nil
    }
}
