@testable import EasyRouter

import Testing
import ViewInspector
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

    @Test func `should render typed root route before registered routes with same id`() {
        let router = Router()
        let typedRoute = ModelRouteMock(id: "root", model: "typed")
        let registeredRoute = ModelRouteMock(id: "root", model: "registered")
        router.registerRoute(registeredRoute)
        router.replaceRoot(with: typedRoute)
        let sut = RouterContext(router: router) { _ in EmptyView() }

        evaluateBody(of: sut)

        #expect(typedRoute.receivedRouters.count == 1)
        #expect(typedRoute.receivedRouters.first === router)
        #expect(registeredRoute.receivedRouters.isEmpty)
    }

    @Test func `should render registered root route when root route instance is absent`() {
        let router = Router()
        let registeredRoute = ModelRouteMock(id: "registered-root", model: "registered")
        router.registerRoute(registeredRoute)
        router.replaceRoot(with: registeredRoute.id)
        let sut = RouterContext(router: router) { _ in EmptyView() }

        evaluateBody(of: sut)

        #expect(registeredRoute.receivedRouters.count == 1)
        #expect(registeredRoute.receivedRouters.first === router)
    }

    @Test func `should render root builder when no root route is configured`() {
        let router = Router()
        var builtRouter: Router?
        let sut = RouterContext(router: router) { router in
            builtRouter = router
            return EmptyView()
        }

        evaluateBody(of: sut)

        #expect(builtRouter === router)
    }

    private func evaluateBody(of view: RouterContext<EmptyView>) {
        // Traversing the custom view causes ViewInspector to evaluate `RouterContext.body`.
        _ = try? view.inspect().view(RouterContext<EmptyView>.self).navigationStack()
    }
}
