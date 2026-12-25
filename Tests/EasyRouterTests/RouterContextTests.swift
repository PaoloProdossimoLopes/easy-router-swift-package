@testable import EasyRouter

import Testing
import SwiftUI

@MainActor
@Suite("RouterContext")
struct RouterContextTests {
    @Test("should inherit from parent router correctly")
    func testShouldInheritFromParentRouterCorrectly() async throws {
        let parent = RouterMock()
        let router = RouterMock()
        let sut = RouterContext(router: router) { _ in EmptyView() }

        sut.routerInherit(from: parent)

        #expect(router.inheritFromParents.count == 1)
        #expect(router.inheritFromParents.first === parent)
        #expect(parent.inheritFromParents.count == 0)
    }

    @Test("should register route correctly")
    func testShouldRegisterRouteCorrectly() async throws {
        let router = RouterMock()
        let sut = RouterContext(router: router) { _ in EmptyView() }

        let route = RouteMock(id: "any-route-mock-id")
        sut.routerRegisterRoute(route)

        #expect(router.registerRoutes.map(\.id) == [route.id])
    }
}
