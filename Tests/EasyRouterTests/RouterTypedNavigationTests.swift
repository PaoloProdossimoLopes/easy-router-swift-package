@testable import EasyRouter

import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Typed Navigation")
struct RouterTypedNavigationTests {
    @Test func `should push typed route adding exactly one destination`() {
        let sut = Router()
        let route = ModelRouteMock(id: "profile-1", model: "profile")

        sut.push(route)

        #expect(sut.navigationStackDestination.count == 1)
        #expect(sut.navigationStackDestination.map(\.id) == [route.id])
    }

    @Test func `should preserve route instance and model when pushing typed route`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "profile-1", model: "model-1")

        sut.push(route)

        let destination = try #require(sut.navigationStackDestination.first)
        let pushedRoute = try #require(destination.route as? ModelRouteMock)

        #expect(pushedRoute === route)
        #expect(pushedRoute.model == "model-1")
    }

    @Test func `should not register typed route when pushing`() {
        let sut = Router()
        let route = ModelRouteMock(id: "profile-1", model: "profile")

        sut.push(route)

        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should respect custom route id when pushing typed route`() {
        let sut = Router()
        let route = ModelRouteMock(id: "custom-profile-id", model: "profile")

        sut.push(route)

        #expect(sut.navigationStackDestination.map(\.id) == ["custom-profile-id"])
    }

    @Test func `should pop typed route from stack`() {
        let sut = Router()
        sut.push(ModelRouteMock(id: "profile-1", model: "profile"))

        sut.pop()

        #expect(sut.navigationStackDestination.isEmpty)
    }

    @Test func `should pop to last occurrence with typed routes`() {
        let sut = Router()
        sut.push(ModelRouteMock(id: "a", model: "a"))
        sut.push(ModelRouteMock(id: "b", model: "b"))
        sut.push(ModelRouteMock(id: "b-2", model: "b-2"))
        sut.push(ModelRouteMock(id: "c", model: "c"))

        sut.pop(toLastOccurrence: "b-2")

        #expect(sut.navigationStackDestination.map(\.id) == ["a", "b", "b-2"])
    }

    @Test func `should push two routes of the same type with different ids`() throws {
        let sut = Router()
        let first = ModelRouteMock(id: "profile-1", model: "first")
        let second = ModelRouteMock(id: "profile-2", model: "second")

        sut.push(first)
        sut.push(second)

        #expect(sut.navigationStackDestination.map(\.id) == ["profile-1", "profile-2"])

        let firstRoute = try #require(sut.navigationStackDestination[0].route as? ModelRouteMock)
        let secondRoute = try #require(sut.navigationStackDestination[1].route as? ModelRouteMock)

        #expect(firstRoute === first)
        #expect(secondRoute === second)
        #expect(firstRoute.model == "first")
        #expect(secondRoute.model == "second")
    }

    @Test func `should use makePresentDestination when presenting typed route`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "checkout", model: "cart")
        let sentinelRoute = RouteMock(id: "sentinel")
        var receivedRoute: (any Route)?
        sut.makePresentDestination = { presentRoute in
            receivedRoute = presentRoute
            return RouterDestination(route: sentinelRoute)
        }

        sut.present(route)

        let capturedRoute = try #require(receivedRoute as? ModelRouteMock)
        #expect(capturedRoute === route)
        #expect(sut.modalSheetDestination?.id == sentinelRoute.id)
        #expect(sut.modalSheetDestination?.route.id == sentinelRoute.id)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test func `should present typed route with a modal child router adapter`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "checkout", model: "cart")

        sut.present(route)

        #expect(sut.registeredRoutes.isEmpty)
        #expect(sut.modalSheetDestination?.id == "PresentRouterAdapter")

        let adapter = try #require(sut.modalSheetDestination?.route as? Router.PresentRouterAdapter)
        #expect(adapter.route.id == route.id)
        #expect((adapter.route as? ModelRouteMock) === route)
    }

    @Test func `should create modal child router inheriting from parent for typed sheet`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "checkout", model: "cart")
        sut.present(route)
        let adapter = try #require(sut.modalSheetDestination?.route as? Router.PresentRouterAdapter)

        let content = adapter.content(router: sut)
        let contextView = try content.inspect().anyView().view(RouterContext<AnyView>.self)
        _ = try? contextView.navigationStack()
        let context = try contextView.actualView()
        let parentRouter = Mirror(reflecting: context)
            .children
            .first(where: { $0.label == "parentRouter" })?
            .value as? Router

        let childRouter = try #require(route.receivedRouters.first)
        #expect(childRouter !== sut)
        #expect(parentRouter === sut)
        #expect(route.receivedRouters.allSatisfy { $0 === childRouter })
    }

    @Test func `should create modal child router inheriting from parent for typed full screen`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "onboarding", model: "step-1")
        sut.presentFullScreen(route)
        let adapter = try #require(sut.modalFullScreenDestination?.route as? Router.PresentRouterAdapter)

        let content = adapter.content(router: sut)
        let contextView = try content.inspect().anyView().view(RouterContext<AnyView>.self)
        _ = try? contextView.navigationStack()
        let context = try contextView.actualView()
        let parentRouter = Mirror(reflecting: context)
            .children
            .first(where: { $0.label == "parentRouter" })?
            .value as? Router

        let childRouter = try #require(route.receivedRouters.first)
        #expect(childRouter !== sut)
        #expect(parentRouter === sut)
        #expect(route.receivedRouters.allSatisfy { $0 === childRouter })
    }

    @Test func `should dismiss typed modal sheet through child router`() {
        let sut = Router()
        let route = ModelRouteMock(id: "checkout", model: "cart")
        sut.present(route)
        let childRouter = Router()
        childRouter.inherit(from: sut)

        childRouter.dismiss()

        #expect(childRouter.parent === sut)
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test func `should use makePresentDestination when presenting typed full screen route`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "onboarding", model: "step-1")
        let sentinelRoute = RouteMock(id: "sentinel-full-screen")
        var receivedRoute: (any Route)?
        sut.makePresentDestination = { presentRoute in
            receivedRoute = presentRoute
            return RouterDestination(route: sentinelRoute)
        }

        sut.presentFullScreen(route)

        let capturedRoute = try #require(receivedRoute as? ModelRouteMock)
        #expect(capturedRoute === route)
        #expect(sut.modalFullScreenDestination?.id == sentinelRoute.id)
        #expect(sut.modalFullScreenDestination?.route.id == sentinelRoute.id)
        #expect(sut.modalSheetDestination == nil)
    }

    @Test func `should present typed full screen route with a modal child router adapter`() throws {
        let sut = Router()
        let route = ModelRouteMock(id: "onboarding", model: "step-1")

        sut.presentFullScreen(route)

        #expect(sut.registeredRoutes.isEmpty)
        #expect(sut.modalFullScreenDestination?.id == "PresentRouterAdapter")

        let adapter = try #require(sut.modalFullScreenDestination?.route as? Router.PresentRouterAdapter)
        #expect(adapter.route.id == route.id)
        #expect((adapter.route as? ModelRouteMock) === route)
    }

    @Test func `should dismiss typed full screen modal through child router`() {
        let sut = Router()
        let route = ModelRouteMock(id: "onboarding", model: "step-1")
        sut.presentFullScreen(route)
        let childRouter = Router()
        childRouter.inherit(from: sut)

        childRouter.dismiss()

        #expect(childRouter.parent === sut)
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test func `should replace stack with typed route`() throws {
        let sut = Router()
        sut.push(ModelRouteMock(id: "old", model: "old"))
        sut.push(ModelRouteMock(id: "older", model: "older"))
        let route = ModelRouteMock(id: "new", model: "new")

        sut.replace(with: route)

        #expect(sut.navigationStackDestination.map(\.id) == ["new"])
        let destination = try #require(sut.navigationStackDestination.first)
        #expect((destination.route as? ModelRouteMock) === route)
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should replace root with typed route and clear stack`() throws {
        let sut = Router()
        sut.push(ModelRouteMock(id: "old", model: "old"))
        let route = ModelRouteMock(id: "root", model: "root-model")

        sut.replaceRoot(with: route)

        #expect(sut.navigationStackDestination.isEmpty)
        #expect(sut.rootRouteId == "root")
        let rootRoute = try #require(sut.rootRoute as? ModelRouteMock)
        #expect(rootRoute === route)
        #expect(rootRoute.model == "root-model")
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should clear typed root when replacing root by registered destination id`() {
        let sut = Router()
        let typedRoot = ModelRouteMock(id: "root", model: "typed")
        let registeredRoot = ModelRouteMock(id: "registered-root", model: "registered")
        sut.registerRoute(registeredRoot)
        sut.replaceRoot(with: typedRoot)

        sut.replaceRoot(with: registeredRoot.id)

        #expect(sut.rootRouteId == registeredRoot.id)
        #expect(sut.rootRoute == nil)
    }

    @Test func `should replace app root with typed route from nested modal hierarchy`() throws {
        let sut = Router()
        let child = Router()
        let grandchild = Router()
        sut.push(ModelRouteMock(id: "sut-push", model: "sut"))
        child.inherit(from: sut)
        sut.present { _ in EmptyView() }
        child.push(ModelRouteMock(id: "child-push", model: "child"))
        grandchild.inherit(from: child)
        child.presentFullScreen { _ in EmptyView() }
        grandchild.push(ModelRouteMock(id: "grandchild-push", model: "grandchild"))
        let route = ModelRouteMock(id: "new-app-root", model: "login")

        grandchild.replaceAppRoot(with: route)

        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
        #expect(sut.navigationStackDestination.isEmpty)
        #expect(child.modalSheetDestination == nil)
        #expect(child.modalFullScreenDestination == nil)
        #expect(child.navigationStackDestination.isEmpty)
        #expect(child.rootRouteId == nil)
        #expect(child.rootRoute == nil)
        #expect(grandchild.modalSheetDestination == nil)
        #expect(grandchild.modalFullScreenDestination == nil)
        #expect(grandchild.navigationStackDestination.isEmpty)
        #expect(grandchild.rootRouteId == nil)
        #expect(grandchild.rootRoute == nil)
        #expect(sut.rootRouteId == route.id)
        let rootRoute = try #require(sut.rootRoute as? ModelRouteMock)
        #expect(rootRoute === route)
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should allow subclasses to override typed navigation methods`() {
        let sut = TypedRouterMock()
        let router: Router = sut
        let route = ModelRouteMock(id: "route", model: "model")

        router.push(route)
        router.present(route)
        router.presentFullScreen(route)
        router.replace(with: route)
        router.replaceRoot(with: route)
        router.replaceAppRoot(with: route)

        #expect(sut.pushedRoutes.map(\.id) == ["route"])
        #expect(sut.presentedRoutes.map(\.id) == ["route"])
        #expect(sut.presentedFullScreenRoutes.map(\.id) == ["route"])
        #expect(sut.replacedRoutes.map(\.id) == ["route"])
        #expect(sut.replacedRootRoutes.map(\.id) == ["route"])
        #expect(sut.replacedAppRootRoutes.map(\.id) == ["route"])
        #expect(sut.navigationStackDestination.isEmpty)
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
        #expect(sut.rootRouteId == nil)
        #expect(sut.rootRoute == nil)
    }
}
