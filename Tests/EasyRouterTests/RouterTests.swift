@testable import EasyRouter

import Testing
import SwiftUI

@MainActor
@Suite("Router")
struct RouterTests {
    @Test("Init")
    func testInit() {
        let sut = Router()

        #expect(sut.modalFullScreenDestination == nil)
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.navigationStackDestination == [])
        #expect(sut.parent == nil)
        #expect(sut.registeredRoutes.map(\.id) == [])
        #expect(sut.rootRouteId == nil)
    }

    @Test("Inherit")
    func testInherit() {
        let anyRoute = RouteMock(id: "any-route-id")
        let anyOtherRoute = RouteMock(id: "any-other-route-id")
        let sut = Router()
        let parent = Router()
        parent.registerRoute(anyRoute)
        parent.registerRoute(anyOtherRoute)

        sut.inherit(from: parent)

        #expect(sut.parent === parent)
        #expect(sut.registeredRoutes.map(\.id) == [anyRoute.id, anyOtherRoute.id])
    }

    @MainActor
    @Suite("Open Link")
    struct OpenLinkTests {
        @Test("with string")
        func testWithString() {
            let absoluteUrl = "https://example.com"
            let sut = Router()
            var urls = [URL]()
            sut.observeOpenLink { openLinkCalledWithUrl in urls.append(openLinkCalledWithUrl) }

            sut.openLink(absoluteUrl)

            #expect(urls.map(\.absoluteString) == [absoluteUrl])
        }

        @Test("with URL")
        func testWithUrl() {
            let absoluteUrl = "https://example.com"
            let sut = Router()
            var urls = [URL]()
            sut.observeOpenLink { openLinkCalledWithUrl in urls.append(openLinkCalledWithUrl) }

            sut.openLink(URL(string: absoluteUrl))

            #expect(urls.map(\.absoluteString) == [absoluteUrl])
        }
    }

    @MainActor
    @Suite("Push")
    struct PushTests {
        @MainActor
        @Suite("Push to id")
        struct PushId {
            @Test("without route registered")
            func testWithoutRoute() async throws {
                let sut = Router()

                sut.push(to: "any")

                #expect(sut.navigationStackDestination.isEmpty)
            }

            @Test("with route registered")
            func testWithRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(route)

                sut.push(to: route.id)

                #expect(sut.navigationStackDestination.map(\.id) == [route.id])
            }

            @Test("with more than one kind of route registered")
            func testWithMoreThanOneRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(RouteMock(id: "any-other"))
                sut.registerRoute(route)
                sut.registerRoute(RouteMock(id: "any-other-other"))

                sut.push(to: route.id)

                #expect(sut.navigationStackDestination.map(\.id) == [route.id])
            }
        }

        @MainActor
        @Suite("Push to view")
        struct PushView {
            @Test("without id")
            func testWithoutId() {
                let id = UUID()
                let sut = Router()
                sut.makeUuid = { id }

                sut.push { _ in EmptyView() }

                #expect(sut.navigationStackDestination.map(\.id) == [id.uuidString])
            }

            @Test("with id")
            func testWithId() {
                let id = "any"
                let sut = Router()

                sut.push(id: id) { _ in EmptyView() }

                #expect(sut.navigationStackDestination.map(\.id) == [id])
            }
        }
    }

    @MainActor
    @Suite("Present")
    struct PresentTests {
        @MainActor
        @Suite("Present id")
        struct PresentId {
            @Test("without route registered")
            func testWithoutRoute() async throws {
                let sut = Router()

                sut.present("any")

                #expect(sut.modalSheetDestination == nil)
            }

            @Test("with route registered")
            func testWithRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(route)

                sut.present(route.id)

                sut.expectModalSheetDestination(wtith: route)
            }

            @Test("with more than one kind of route registered")
            func testWithMoreThanOneRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(RouteMock(id: "any-other"))
                sut.registerRoute(route)
                sut.registerRoute(RouteMock(id: "any-other-other"))

                sut.present(route.id)

                sut.expectModalSheetDestination(wtith: route)
            }
        }

        @MainActor
        @Suite("Present view")
        struct PresentView {
            @Test("without id")
            func testWithoutId() {
                let id = UUID()
                let sut = Router()
                sut.makeUuid = { id }

                sut.present { _ in EmptyView() }

                sut.expectModalSheetDestination(wtith: RouteMock(id: id.uuidString))
            }

            @Test("with id")
            func testWithId() {
                let id = "any"
                let sut = Router()

                sut.present(id: id) { _ in EmptyView() }

                sut.expectModalSheetDestination(wtith: RouteMock(id: id))
            }
        }
    }

    @MainActor
    @Suite("PresentFullScreen")
    struct PresentFullScreenTests {
        @MainActor
        @Suite("Present id")
        struct PresentId {
            @Test("without route registered")
            func testWithoutRoute() async throws {
                let sut = Router()

                sut.presentFullScreen("any")

                #expect(sut.modalSheetDestination == nil)
            }

            @Test("with route registered")
            func testWithRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(route)

                sut.presentFullScreen(route.id)

                sut.expectModalFullScreenDestination(wtith: route)
            }

            @Test("with more than one kind of route registered")
            func testWithMoreThanOneRoute() async throws {
                let route = RouteMock(id: "any")
                let sut = Router()
                sut.registerRoute(RouteMock(id: "any-other"))
                sut.registerRoute(route)
                sut.registerRoute(RouteMock(id: "any-other-other"))

                sut.presentFullScreen(route.id)

                sut.expectModalFullScreenDestination(wtith: route)
            }
        }

        @MainActor
        @Suite("Present view")
        struct PresentView {
            @Test("without id")
            func testWithoutId() {
                let id = UUID()
                let sut = Router()
                sut.makeUuid = { id }

                sut.presentFullScreen { _ in EmptyView() }

                sut.expectModalFullScreenDestination(wtith: RouteMock(id: id.uuidString))
            }

            @Test("with id")
            func testWithId() {
                let id = "any"
                let sut = Router()

                sut.presentFullScreen(id: id) { _ in EmptyView() }

                sut.expectModalFullScreenDestination(wtith: RouteMock(id: id))
            }
        }
    }

    @MainActor
    @Suite("Pop")
    struct PopTests {
        @Test("pop from empty stack")
        func testPopFromEmptyStack() {
            let sut = Router()

            sut.pop()

            #expect(sut.navigationStackDestination == [])
        }

        @Test("pop single item from stack")
        func testPopSingleItemFromStack() {
            let id = "id-1"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }

            #expect(sut.navigationStackDestination.map(\.id) == [id])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [])
        }

        @Test("pop multiple identical items from stack")
        func testPopMultipleIdenticalItemsFromStack() {
            let id = "id-1"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }

            #expect(sut.navigationStackDestination.map(\.id) == [id, id, id])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [id, id])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [id])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [])
        }

        @Test("pop multiple different items from stack")
        func testPopMultipleDifferentItemsFromStack() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }

            #expect(sut.navigationStackDestination.map(\.id) == [id1, id2, id3])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [id1, id2])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [id1])

            sut.pop()

            #expect(sut.navigationStackDestination.map(\.id) == [])
        }

        @Test("pop to last occurrence of item")
        func testPopToLastOccurrenceOfItem() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }

            sut.pop(toLastOccurrence: id3)

            #expect(sut.navigationStackDestination.map(\.id) == [id1, id1, id2, id3, id3])
        }

        @Test("pop to first occurrence of item")
        func testPopToFirstOccurrenceOfItem() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }

            sut.pop(toFirstOccurrence: id3)

            #expect(sut.navigationStackDestination.map(\.id) == [id1, id1, id2, id3])
        }

        @Test("pop to last occurrence of first item")
        func testPopToLastOccurrenceOfFirstItem() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }

            sut.pop(toLastOccurrence: id1)

            #expect(sut.navigationStackDestination.map(\.id) == [id1, id1])
        }

        @Test("pop to first occurrence of first item")
        func testPopToFirstOccurrenceOfFirstItem() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }

            sut.pop(toFirstOccurrence: id1)

            #expect(sut.navigationStackDestination.map(\.id) == [id1])
        }

        @Test("pop to last occurrence with identical items")
        func testPopToLastOccurrenceWithIdenticalItems() {
            let id = "id-1"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }

            sut.pop(toLastOccurrence: id)

            #expect(sut.navigationStackDestination.map(\.id) == [id, id, id])
        }

        @Test("pop to first occurrence with identical items")
        func testPopToFirstOccurrenceWithIdenticalItems() {
            let id = "id-1"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }

            sut.pop(toFirstOccurrence: id)

            #expect(sut.navigationStackDestination.map(\.id) == [id])
        }

        @Test("pop to last occurrence of middle item")
        func testPopToLastOccurrenceOfMiddleItem() {
            let id = "id-1"
            let otherId = "other"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }
            sut.push(id: otherId) { _ in EmptyView() }
            sut.push(id: id) { _ in EmptyView() }

            sut.pop(toLastOccurrence: id)

            #expect(sut.navigationStackDestination.map(\.id) == [id, id])
        }

        @Test("pop to last occurrence with single item")
        func testPopToLastOccurrenceWithSingleItem() {
            let id = "id-1"
            let sut = Router()
            sut.push(id: id) { _ in EmptyView() }

            sut.pop(toLastOccurrence: id)

            #expect(sut.navigationStackDestination.map(\.id) == [id])
        }

        @Test("pop to root")
        func testPopToRoot() {
            let id1 = "id-1"
            let id2 = "id-2"
            let id3 = "id-3"
            let sut = Router()
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id1) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id3) { _ in EmptyView() }
            sut.push(id: id2) { _ in EmptyView() }

            sut.popToRoot()

            #expect(sut.navigationStackDestination.map(\.id) == [])
        }
    }

    @MainActor
    @Suite("Dismiss")
    struct DismissTests {
        @Test("dismiss when no modals are presented")
        func testDismissWhenNoModalsArePresented() {
            let sut = Router()

            sut.dismiss()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("dismiss modal sheet should not work")
        func testDismissModalSheetShouldNotWork() {
            let sut = Router()
            sut.present(id: "any") { _ in EmptyView() }

            sut.dismiss()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("dismiss modal sheet through child router")
        func testDismissModalSheetThroughChildRouter() {
            let sut = Router()
            let children = Router()
            children.inherit(from: sut)
            sut.present(id: "any") { _ in EmptyView() }

            children.dismiss()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("dismiss modal full screen should not work")
        func testDismissModalFullScreenShouldNotWork() {
            let sut = Router()
            sut.presentFullScreen(id: "any") { _ in EmptyView() }

            sut.dismiss()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination != nil)
        }

        @Test("dismiss modal full screen through child router")
        func testDismissModalFullScreenThroughChildRouter() {
            let sut = Router()
            let children = Router()
            children.inherit(from: sut)
            sut.presentFullScreen(id: "any") { _ in EmptyView() }

            children.dismiss()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("dismiss in complex router hierarchy with multiple modals")
        func testDismissInComplexRouterHierarchyWithMultipleModals() {
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            children1.simulateSheetPresentation(sut)
            children2.simulateFullScreenPresentation(children1)
            children3.simulateSheetPresentation(children2)
            children4.simulateSheetPresentation(children3)

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)

            children4.dismiss()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.rootRouteId == nil)
        }

        @Test("dismissAll in complex router hierarchy with multiple modals")
        func testDismissAllInComplexRouterHierarchyWithMultipleModals() {
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            children1.simulateSheetPresentation(sut)
            children2.simulateFullScreenPresentation(children1)
            children3.simulateSheetPresentation(children2)
            children4.simulateSheetPresentation(children3)

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)

            children4.dismissAll()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.rootRouteId == nil)
        }
    }

    @MainActor
    @Suite("PopToAppRoot")
    struct PopToAppRootTests {
        @Test("return to app root from complex hierarchy with multiple modals and navigation stacks")
        func testReturnToAppRootFromComplexHierarchyWithMultipleModalsAndNavigationStacks() {
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)

            children4.returnToAppRoot()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 0)
            #expect(children4.rootRouteId == nil)
        }

        @Test("pop to root from complex hierarchy should not dismiss modals")
        func testPopToRootFromComplexHierarchyShouldNotDismissModals() {
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)

            children4.popToRoot()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 0)
            #expect(children4.rootRouteId == nil)
        }
    }

    @MainActor
    @Suite("ReplaceAppRoot")
    struct ReplaceAppRootTests {
        @Test("replace app root from complex hierarchy with multiple modals and navigation stacks")
        func testReplaceAppRootFromComplexHierarchyWithMultipleModalsAndNavigationStacks() async throws {
            let id = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)

            children4.replaceAppRoot(id: id) { _ in EmptyView() }

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 0)
        }

        @Test("replace app root from simple navigation stack")
        func testReplaceAppRootFromSimpleNavigationStack() async throws {
            let id = UUID().uuidString
            let sut = Router()
            sut.simulatePush()
            sut.simulatePush()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 2)
            #expect(sut.rootRouteId == nil)

            sut.replaceAppRoot(id: id) { _ in EmptyView() }

            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(sut.rootRouteId == id)
        }
    }

    @MainActor
    @Suite("ReplaceRoot")
    struct ReplaceRootTests {
        @Test("replace root from complex hierarchy with multiple modals and navigation stacks")
        func testReplaceRootFromComplexHierarchyWithMultipleModalsAndNavigationStacks() async throws {
            let id = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.replaceRoot(id: id) { _ in EmptyView() }

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 0)
            #expect(children4.rootRouteId == id)
        }

        @Test("replace root from simple navigation stack")
        func testReplaceRootFromSimpleNavigationStack() async throws {
            let id = UUID().uuidString
            let sut = Router()
            sut.simulatePush()
            sut.simulatePush()

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 2)
            #expect(sut.rootRouteId == nil)

            sut.replaceRoot(id: id) { _ in EmptyView() }

            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(sut.rootRouteId == id)
        }
    }

    @MainActor
    @Suite("PushToDeeplink")
    struct PushToDeeplinkTests {
        @Test("push to deeplink with string")
        func testPushToDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }

            sut.pushToDeeplink("app://feature")

            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("push to deeplink with URL")
        func testPushToDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }

            sut.pushToDeeplink(URL(string: "app://feature")!)

            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("push to deeplink without registered route")
        func testPushToDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .push)
            }

            sut.pushToDeeplink("app://unregistered")

            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("push to deeplink with invalid URL")
        func testPushToDeeplinkWithInvalidUrl() {
            let sut = Router()
            sut.makeDeeplink = { _ in nil }

            sut.pushToDeeplink("invalid-url")

            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }
    }

    @MainActor
    @Suite("PresentToDeeplink")
    struct PresentToDeeplinkTests {
        @Test("present to deeplink with string")
        func testPresentToDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .sheet)
            }

            sut.presentToDeeplink("app://feature")

            sut.expectModalSheetDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }

        @Test("present to deeplink with URL")
        func testPresentToDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .sheet)
            }

            sut.presentToDeeplink(URL(string: "app://feature")!)

            sut.expectModalSheetDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }

        @Test("present to deeplink without registered route")
        func testPresentToDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .sheet)
            }

            sut.presentToDeeplink("app://unregistered")

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }
    }

    @MainActor
    @Suite("ReplaceToDeeplink")
    struct ReplaceToDeeplinkTests {
        @Test("replace to deeplink with string")
        func testReplaceToDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replace)
            }

            sut.replaceToDeeplink("app://feature")

            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace to deeplink with URL")
        func testReplaceToDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replace)
            }

            sut.replaceToDeeplink(URL(string: "app://feature")!)

            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace to deeplink without registered route")
        func testReplaceToDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .replace)
            }

            sut.replaceToDeeplink("app://unregistered")

            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }
    }

    @MainActor
    @Suite("PresentFullScreenToDeeplink")
    struct PresentFullScreenToDeeplinkTests {
        @Test("present full screen to deeplink with string")
        func testPresentFullScreenToDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .fullScreen)
            }

            sut.presentFullScreenToDeeplink("app://feature")

            sut.expectModalFullScreenDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }

        @Test("present full screen to deeplink with URL")
        func testPresentFullScreenToDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .fullScreen)
            }

            sut.presentFullScreenToDeeplink(URL(string: "app://feature")!)

            sut.expectModalFullScreenDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }

        @Test("present full screen to deeplink without registered route")
        func testPresentFullScreenToDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .fullScreen)
            }

            sut.presentFullScreenToDeeplink("app://unregistered")

            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.isEmpty)
        }
    }

    @MainActor
    @Suite("ReplaceRootDeeplink")
    struct ReplaceRootDeeplinkTests {
        @Test("replace root deeplink with string")
        func testReplaceRootDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceRoot)
            }

            sut.replaceRootDeeplink("app://feature")

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace root deeplink with URL")
        func testReplaceRootDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceRoot)
            }

            sut.replaceRootDeeplink(URL(string: "app://feature")!)

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace root deeplink without registered route")
        func testReplaceRootDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .replaceRoot)
            }

            sut.replaceRootDeeplink("app://unregistered")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }
    }

    @MainActor
    @Suite("ReplaceAppRootDeeplink")
    struct ReplaceAppRootDeeplinkTests {
        @Test("replace app root deeplink with string")
        func testReplaceAppRootDeeplinkWithString() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceAppRoot)
            }

            sut.replaceAppRootDeeplink("app://feature")

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace app root deeplink with URL")
        func testReplaceAppRootDeeplinkWithUrl() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceAppRoot)
            }

            sut.replaceAppRootDeeplink(URL(string: "app://feature")!)

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("replace app root deeplink without registered route")
        func testReplaceAppRootDeeplinkWithoutRegisteredRoute() {
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: "unregistered", presentationStyle: .replaceAppRoot)
            }

            sut.replaceAppRootDeeplink("app://unregistered")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.isEmpty)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }
    }

    @MainActor
    @Suite("OpenDeeplink")
    struct OpenDeeplinkTests {
        @Test("open deeplink with URL callback")
        func testOpenDeeplinkWithUrlCallback() {
            let urlString = "app://feature"
            var urls = [URL?]()
            let sut = Router()
            sut.makeDeeplink = { url in
                urls.append(url)
                return Router.Deeplink(url)
            }

            sut.openDeeplink(urlString)

            #expect(urls.map { $0?.absoluteString } == [urlString])
        }

        @Test("open deeplink with push style without registered route")
        func testOpenDeeplinkWithPushStyleWithoutRegisteredRoute() {
            let destinationId = "feature"
            let sut = Router()
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }

            sut.openDeeplink("any")

            #expect(sut.navigationStackDestination.map(\.id) == [])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with push style with registered route")
        func testOpenDeeplinkWithPushStyleWithRegisteredRoute() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with push style and registered route")
        func testOpenDeeplinkWithPushStyleAndRegisteredRoute() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with full screen style")
        func testOpenDeeplinkWithFullScreenStyle() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .fullScreen)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.map(\.id) == [])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination?.id == "PresentRouterAdapter")
            #expect((sut.modalFullScreenDestination?.route as? Router.PresentRouterAdapter)?.id == "PresentRouterAdapter")
            #expect((sut.modalFullScreenDestination?.route as? Router.PresentRouterAdapter)?.route.id == "feature")
        }

        @Test("open deeplink with sheet style")
        func testOpenDeeplinkWithSheetStyle() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .sheet)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.map(\.id) == [])
            #expect(sut.modalSheetDestination?.id == "PresentRouterAdapter")
            #expect((sut.modalSheetDestination?.route as? Router.PresentRouterAdapter)?.id == "PresentRouterAdapter")
            #expect((sut.modalSheetDestination?.route as? Router.PresentRouterAdapter)?.route.id == "feature")
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with replace style")
        func testOpenDeeplinkWithReplaceStyle() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replace)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == nil)
            #expect(sut.navigationStackDestination.map(\.id) == ["feature"])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with replace root style")
        func testOpenDeeplinkWithReplaceRootStyle() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceRoot)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.map(\.id) == [])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with replace app root style")
        func testOpenDeeplinkWithReplaceAppRootStyle() {
            let destinationId = "feature"
            let sut = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceAppRoot)
            }

            sut.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.navigationStackDestination.map(\.id) == [])
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
        }

        @Test("open deeplink with replace style in complex hierarchy")
        func testOpenDeeplinkWithReplaceStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            children4.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replace)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openDeeplink("https://any.com")

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children1.rootRouteId == nil)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children2.rootRouteId == nil)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children3.rootRouteId == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [destinationId])
            #expect(children4.rootRouteId == nil)
        }


        @Test("open deeplink with replace root style in complex hierarchy")
        func testOpenDeeplinkWithReplaceRootStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            children4.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceRoot)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == nil)
            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children1.rootRouteId == nil)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children2.rootRouteId == nil)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children3.rootRouteId == nil)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == destinationId)
        }

        @Test("open deeplink with replace app root style in complex hierarchy")
        func testOpenDeeplinkWithReplaceAppRootStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            children4.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceAppRoot)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openDeeplink("https://any.com")

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 0)
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with push style in complex hierarchy")
        func testOpenAppWithDeeplinkWithPushStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .push)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == nil)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with sheet style in complex hierarchy")
        func testOpenAppWithDeeplinkWithSheetStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .sheet)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == nil)
            sut.expectModalSheetDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with full screen style in complex hierarchy")
        func testOpenAppWithDeeplinkWithFullScreenStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .fullScreen)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == nil)
            #expect(sut.modalSheetDestination == nil)
            sut.expectModalFullScreenDestination(wtith: RouteMock(id: destinationId))
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with replace style in complex hierarchy")
        func testOpenAppWithDeeplinkWithReplaceStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replace)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == nil)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.map(\.id) == [destinationId])
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with replace root style in complex hierarchy")
        func testOpenAppWithDeeplinkWithReplaceRootStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceRoot)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }

        @Test("open app with deeplink with replace app root style in complex hierarchy")
        func testOpenAppWithDeeplinkWithReplaceAppRootStyleInComplexHierarchy() async throws {
            let destinationId = UUID().uuidString
            let sut = Router()
            let children1 = Router()
            let children2 = Router()
            let children3 = Router()
            let children4 = Router()
            sut.registerRoute(RouteMock(id: destinationId))
            sut.makeDeeplink = { _ in
                Router.Deeplink(scheme: "app", destinationId: destinationId, presentationStyle: .replaceAppRoot)
            }
            sut.simulatePush()
            children1.simulateSheetPresentation(sut)
            children1.simulatePush()
            children1.simulatePush()
            children2.simulateFullScreenPresentation(children1)
            children2.simulatePush()
            children2.simulatePush()
            children2.simulatePush()
            children3.simulateSheetPresentation(children2)
            children3.simulatePush()
            children4.simulateSheetPresentation(children3)
            children4.simulatePush()

            #expect(sut.modalSheetDestination != nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 1)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination != nil)
            #expect(children1.navigationStackDestination.count == 2)
            #expect(children2.modalSheetDestination != nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 3)
            #expect(children3.modalSheetDestination != nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 1)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.count == 1)
            #expect(children4.rootRouteId == nil)

            children4.openAppWithDeeplink(try #require(URL(string: "https://any.com")))

            #expect(sut.rootRouteId == destinationId)
            #expect(sut.modalSheetDestination == nil)
            #expect(sut.modalFullScreenDestination == nil)
            #expect(sut.navigationStackDestination.count == 0)
            #expect(children1.rootRouteId == nil)
            #expect(children1.modalSheetDestination == nil)
            #expect(children1.modalFullScreenDestination == nil)
            #expect(children1.navigationStackDestination.count == 0)
            #expect(children2.rootRouteId == nil)
            #expect(children2.modalSheetDestination == nil)
            #expect(children2.modalFullScreenDestination == nil)
            #expect(children2.navigationStackDestination.count == 0)
            #expect(children3.rootRouteId == nil)
            #expect(children3.modalSheetDestination == nil)
            #expect(children3.modalFullScreenDestination == nil)
            #expect(children3.navigationStackDestination.count == 0)
            #expect(children4.modalSheetDestination == nil)
            #expect(children4.modalFullScreenDestination == nil)
            #expect(children4.navigationStackDestination.map(\.id) == [])
            #expect(children4.rootRouteId == nil)
        }
    }

    @Test("pop to first occurrence with non-existent id should not change stack")
    func testPopToFirstOccurrenceWithNonExistentIdShouldNotChangeStack() {
        let sut = Router()
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])

        sut.pop(toFirstOccurrence: UUID().uuidString)

        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
    }

    @Test("replace should clear navigation stack and set new destination")
    func testReplaceShouldClearNavigationStackAndSetNewDestination() {
        let id = UUID().uuidString
        let sut = Router()
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replace(id: id) { _ in EmptyView() }

        #expect(sut.navigationStackDestination.map(\.id) == [id])
    }

    @Test("present full screen should set modal full screen destination")
    func testPresentFullScreenShouldSetModalFullScreenDestination() {
        let id = UUID().uuidString
        let sut = Router()
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.presentFullScreen(id: id) { _ in EmptyView() }

        sut.expectModalFullScreenDestination(wtith: RouteMock(id: id))
    }

    @Test("replace app root deeplink with invalid deeplink should not change state")
    func testReplaceAppRootDeeplinkWithInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceAppRootDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace root deeplink with invalid deeplink should not change state")
    func testReplaceRootDeeplinkWithInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceRootDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace root deeplink with invalid deeplink should not change state duplicate")
    func testReplaceRootDeeplinkWithInvalidDeeplinkShouldNotChangeStateDuplicate() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceRootDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("present full screen to deeplink with invalid deeplink should not change state")
    func testPresentFullScreenToDeeplinkWithInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.presentFullScreenToDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace app root deeplink with string and invalid deeplink should not change state")
    func testReplaceAppRootDeeplinkWithStringAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceAppRootDeeplink("https://any.com")

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace root deeplink with string and invalid deeplink should not change state")
    func testReplaceRootDeeplinkWithStringAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceRootDeeplink("https://any.com")

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("present full screen to deeplink with string and invalid deeplink should not change state")
    func testPresentFullScreenToDeeplinkWithStringAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.presentFullScreenToDeeplink("https://any.com")

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("present to deeplink with string and invalid deeplink should not change state")
    func testPresentToDeeplinkWithStringAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.presentToDeeplink("https://any.com")

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("present to deeplink with URL and invalid deeplink should not change state")
    func testPresentToDeeplinkWithUrlAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.presentToDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace to deeplink with string and invalid deeplink should not change state")
    func testReplaceToDeeplinkWithStringAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceToDeeplink("https://any.com")

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("replace to deeplink with URL and invalid deeplink should not change state")
    func testReplaceToDeeplinkWithUrlAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.replaceToDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }

    @Test("push to deeplink with URL and invalid deeplink should not change state")
    func testPushToDeeplinkWithUrlAndInvalidDeeplinkShouldNotChangeState() throws {
        let sut = Router()
        sut.makeDeeplink = { _ in nil }
        sut.simulatePush()
        sut.simulatePush()
        sut.simulatePush()

        sut.pushToDeeplink(try #require(URL(string: "https://any.com")))

        #expect(sut.rootRouteId == nil)
        #expect(sut.navigationStackDestination.map(\.id) == ["any", "any", "any"])
        #expect(sut.modalSheetDestination == nil)
        #expect(sut.modalFullScreenDestination == nil)
    }
}

extension Router {
    func observeOpenLink(_ open: @escaping (URL) -> Void) {
        let openUrlAction = OpenURLAction { url in
            open(url)
            return .handled
        }
        let depplinkHandler = Router.DeeplinkHandler(openURL: openUrlAction)
        configureDeeplinkHandler(depplinkHandler)
    }

    func expectModalSheetDestination(wtith route: RouteMock, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(modalSheetDestination?.id == "PresentRouterAdapter", sourceLocation: sourceLocation)

        guard let presentRouterAdapter = modalSheetDestination?.route as? Router.PresentRouterAdapter else {
            Issue.record("Modal sheet destination was not called with PresentRouterAdapter", sourceLocation: sourceLocation)
            return
        }

        #expect(presentRouterAdapter.id == "PresentRouterAdapter", sourceLocation: sourceLocation)
        #expect(presentRouterAdapter.route.id == route.id, sourceLocation: sourceLocation)
    }

    func expectModalFullScreenDestination(wtith route: RouteMock, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(modalFullScreenDestination?.id == "PresentRouterAdapter", sourceLocation: sourceLocation)

        guard let presentRouterAdapter = modalFullScreenDestination?.route as? Router.PresentRouterAdapter else {
            Issue.record("Modal modal full screen destination was not called with PresentRouterAdapter", sourceLocation: sourceLocation)
            return
        }

        #expect(presentRouterAdapter.id == "PresentRouterAdapter", sourceLocation: sourceLocation)
        #expect(presentRouterAdapter.route.id == route.id, sourceLocation: sourceLocation)
    }

    func simulatePush() {
        push(id: "any") { _ in EmptyView() }
    }

    func simulateSheetPresentation(_ parent: Router) {
        inherit(from: parent)
        parent.present(id: "any") { _ in EmptyView() }
    }

    func simulateFullScreenPresentation(_ parent: Router) {
        inherit(from: parent)
        parent.presentFullScreen(id: "any") { _ in EmptyView() }
    }
}
