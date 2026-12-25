@testable import EasyRouter

import SwiftUI
import Testing

@MainActor
@Suite("Dynamic Route Registration")
struct RouterDynamicRouteRegistrationTests {
    @Test func `should use latest content when pushing same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.push(id: "same") { _ in RecordingView("first", recorder: recorder) }
        sut.push(id: "same") { _ in RecordingView("second", recorder: recorder) }

        #expect(sut.navigationStackDestination.map(\.id) == ["same", "same"])

        let latestDestination = try #require(sut.navigationStackDestination.last)
        _ = latestDestination.route.content(router: sut)

        #expect(recorder.value == "second")
    }

    @Test func `should not duplicate registered routes when pushing same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.push(id: "same") { _ in RecordingView("first", recorder: recorder) }
        sut.push(id: "same") { _ in RecordingView("second", recorder: recorder) }

        #expect(sut.registeredRoutes.map(\.id) == ["same"])
        #expect(sut.registeredRoutes.count == 1)

        sut.push(to: "same")

        let destination = try #require(sut.navigationStackDestination.last)
        _ = destination.route.content(router: sut)

        #expect(recorder.value == "second")
    }

    @Test func `should use latest content and not duplicate routes when presenting same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.present(id: "modal") { _ in RecordingView("first", recorder: recorder) }
        sut.present(id: "modal") { _ in RecordingView("second", recorder: recorder) }

        let adapter = try #require(sut.modalSheetDestination?.route as? Router.PresentRouterAdapter)
        _ = adapter.route.content(router: sut)

        #expect(adapter.route.id == "modal")
        #expect(recorder.value == "second")
        #expect(sut.registeredRoutes.map(\.id) == ["modal"])
        #expect(sut.registeredRoutes.count == 1)
    }

    @Test func `should use latest content and not duplicate routes when presenting full screen same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.presentFullScreen(id: "modal") { _ in RecordingView("first", recorder: recorder) }
        sut.presentFullScreen(id: "modal") { _ in RecordingView("second", recorder: recorder) }

        let adapter = try #require(sut.modalFullScreenDestination?.route as? Router.PresentRouterAdapter)
        _ = adapter.route.content(router: sut)

        #expect(adapter.route.id == "modal")
        #expect(recorder.value == "second")
        #expect(sut.registeredRoutes.map(\.id) == ["modal"])
        #expect(sut.registeredRoutes.count == 1)
    }

    @Test func `should use latest content and not duplicate routes when replacing same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.replace(id: "detail") { _ in RecordingView("first", recorder: recorder) }
        sut.replace(id: "detail") { _ in RecordingView("second", recorder: recorder) }

        let destination = try #require(sut.navigationStackDestination.first)
        _ = destination.route.content(router: sut)

        #expect(sut.navigationStackDestination.map(\.id) == ["detail"])
        #expect(recorder.value == "second")
        #expect(sut.registeredRoutes.map(\.id) == ["detail"])
        #expect(sut.registeredRoutes.count == 1)
    }

    @Test func `should use latest content and not duplicate routes when replacing root with same explicit id twice`() throws {
        let sut = Router()
        let recorder = ContentRecorder()

        sut.replaceRoot(id: "root") { _ in RecordingView("first", recorder: recorder) }
        sut.replaceRoot(id: "root") { _ in RecordingView("second", recorder: recorder) }

        let rootRoute = try #require(sut.rootRoute)
        _ = rootRoute.content(router: sut)

        #expect(sut.rootRouteId == "root")
        #expect(recorder.value == "second")
        #expect(sut.registeredRoutes.map(\.id) == ["root"])
        #expect(sut.registeredRoutes.count == 1)
    }

    @Test func `should not register dynamic route with automatic id when pushing`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000001")! }

        sut.push { _ in EmptyView() }

        #expect(sut.navigationStackDestination.map(\.id) == ["00000000-0000-0000-0000-000000000001"])
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should not register dynamic route with automatic id when presenting`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000002")! }

        sut.present { _ in EmptyView() }

        #expect(sut.modalSheetDestination?.id == "PresentRouterAdapter")
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should not register dynamic route with automatic id when presenting full screen`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000003")! }

        sut.presentFullScreen { _ in EmptyView() }

        #expect(sut.modalFullScreenDestination?.id == "PresentRouterAdapter")
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should not register dynamic route with automatic id when replacing`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000004")! }

        sut.replace { _ in EmptyView() }

        #expect(sut.navigationStackDestination.map(\.id) == ["00000000-0000-0000-0000-000000000004"])
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should not register dynamic route with automatic id when replacing root`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000005")! }

        sut.replaceRoot { _ in EmptyView() }

        #expect(sut.rootRouteId == "00000000-0000-0000-0000-000000000005")
        #expect(sut.rootRoute != nil)
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should not register dynamic route with automatic id when replacing app root`() {
        let sut = Router()
        sut.makeUuid = { UUID(uuidString: "00000000-0000-0000-0000-000000000006")! }

        sut.replaceAppRoot { _ in EmptyView() }

        #expect(sut.rootRouteId == "00000000-0000-0000-0000-000000000006")
        #expect(sut.rootRoute != nil)
        #expect(sut.registeredRoutes.isEmpty)
    }

    @Test func `should keep explicit dynamic route registered for push by id`() {
        let sut = Router()

        sut.push(id: "detail") { _ in EmptyView() }
        sut.push(to: "detail")

        #expect(sut.registeredRoutes.map(\.id) == ["detail"])
        #expect(sut.navigationStackDestination.map(\.id) == ["detail", "detail"])
    }

    @Test func `should keep explicit dynamic route registered for present by id`() {
        let sut = Router()

        sut.present(id: "sheet") { _ in EmptyView() }
        sut.present("sheet")

        #expect(sut.registeredRoutes.map(\.id) == ["sheet"])
        #expect(sut.modalSheetDestination?.id == "PresentRouterAdapter")
    }

    @Test func `should keep explicit dynamic route registered for replace by id`() {
        let sut = Router()

        sut.replace(id: "replace") { _ in EmptyView() }
        sut.replace(with: "replace")

        #expect(sut.registeredRoutes.map(\.id) == ["replace"])
        #expect(sut.navigationStackDestination.map(\.id) == ["replace"])
    }

    @Test func `should keep explicit dynamic route registered for replace root by id`() {
        let sut = Router()

        sut.replaceRoot(id: "root") { _ in EmptyView() }
        sut.replaceRoot(with: "root")

        #expect(sut.registeredRoutes.map(\.id) == ["root"])
        #expect(sut.rootRouteId == "root")
        #expect(sut.rootRoute == nil)
    }

    @Test func `should register explicit dynamic app root on app root without duplicates`() throws {
        let root = Router()
        let child = Router()
        child.inherit(from: root)
        root.present { _ in EmptyView() }
        let recorder = ContentRecorder()

        child.replaceAppRoot(id: "login") { _ in RecordingView("first", recorder: recorder) }
        child.replaceAppRoot(id: "login") { _ in RecordingView("second", recorder: recorder) }

        #expect(root.registeredRoutes.map(\.id) == ["login"])
        #expect(root.registeredRoutes.count == 1)
        #expect(root.rootRouteId == "login")
        #expect(root.modalSheetDestination == nil)
        #expect(child.rootRouteId == nil)
        #expect(child.rootRoute == nil)

        let rootRoute = try #require(root.rootRoute)
        _ = rootRoute.content(router: root)
        #expect(recorder.value == "second")
    }

    @Test func `should replace registered route with same id instead of appending`() throws {
        let sut = Router()
        let first = ModelRouteMock(id: "same", model: "first")
        let other = ModelRouteMock(id: "other", model: "other")
        let second = ModelRouteMock(id: "same", model: "second")

        sut.registerRoute(first)
        sut.registerRoute(other)
        sut.registerRoute(second)

        #expect(sut.registeredRoutes.map(\.id) == ["same", "other"])

        let registeredRoute = try #require(sut.registeredRoutes.first as? ModelRouteMock)
        #expect(registeredRoute === second)
    }
}

private final class ContentRecorder {
    var value: String?
}

private struct RecordingView: View {
    init(_ value: String, recorder: ContentRecorder) {
        recorder.value = value
    }

    var body: some View {
        EmptyView()
    }
}
