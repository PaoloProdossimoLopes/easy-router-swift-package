import Foundation

/// Represents a navigation destination in the routing system.
///
/// `RouterDestination` encapsulates a route (`Route`) and provides conformance to
/// `Hashable` and `Identifiable`, allowing its use as a navigation element
/// in SwiftUI's `NavigationStack`.
///
/// This struct is used internally by the routing system to manage
/// the navigation stack (`navigationStackDestination`) and modal destinations.
///
/// - Note: Equality and hash are based exclusively on the route's `id`,
///   not on the route instance itself.
///
/// ## Internal Usage
///
/// ```swift
/// // The Router creates RouterDestination automatically
/// router.push(to: "MyRoute")
/// // Internally: navigationStackDestination.append(RouterDestination(route: route))
/// ```
///
/// ## Features
///
/// - **Hashable**: Allows use in hash-based collections (Set, Dictionary)
/// - **Identifiable**: Allows use in ForEach loops and other SwiftUI APIs
/// - **Equatable**: Route id-based comparison to avoid duplicate renders
@available(macOS 14.0, *)
@available(iOS 18.0, *)
@MainActor public struct RouterDestination: @MainActor Hashable, @MainActor Identifiable {
    /// Compares two `RouterDestination` instances based solely on route ids.
    ///
    /// - Parameters:
    ///   - lhs: First `RouterDestination` instance to compare
    ///   - rhs: Second `RouterDestination` instance to compare
    /// - Returns: `true` if the route ids are equal, otherwise `false`
    public static func == (lhs: RouterDestination, rhs: RouterDestination) -> Bool {
        lhs.route.id == rhs.route.id
    }
    
    /// Unique destination identifier, derived from the route's id.
    ///
    /// This identifier is used by SwiftUI to track destinations in navigation
    /// and ensure correct rendering.
    public var id: String {
        route.id
    }
    
    /// Hash value based on the route's id.
    ///
    /// - Returns: Hash value of the route identifier
    public var hashValue: Int {
        route.id.hashValue
    }
    
    /// Hashable protocol implementation.
    ///
    /// Combines the route id into the provided hasher, allowing `RouterDestination`
    /// to be used in hash-based collections.
    ///
    /// - Parameter hasher: Hasher into which the id will be combined
    public func hash(into hasher: inout Hasher) {
        route.id.hash(into: &hasher)
    }
    
    /// The encapsulated route that defines the destination's content.
    ///
    /// This property stores any type conforming to the `Route` protocol,
    /// using type erasure (`any Route`) to allow heterogeneity in the
    /// navigation stack.
    public let route: any Route
}
