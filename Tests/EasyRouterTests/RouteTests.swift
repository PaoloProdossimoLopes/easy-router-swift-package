@testable import EasyRouter

import SwiftUI
import Testing

@MainActor
@Suite("Route")
struct RouteTests {
    @Test func `should use the type name as the default id`() {
        let sut = DefaultIdRoute()

        #expect(sut.id == String(describing: DefaultIdRoute.self))
        #expect(!sut.id.isEmpty)
    }

    @Test func `should keep a custom id when provided`() {
        let sut = CustomIdRoute(itemId: "123")

        #expect(sut.id == "CustomIdRoute-123")
    }
}

private struct DefaultIdRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(EmptyView())
    }
}

private struct CustomIdRoute: Route {
    let itemId: String

    var id: String { "CustomIdRoute-\(itemId)" }

    func content(router: Router) -> AnyView {
        AnyView(EmptyView())
    }
}
