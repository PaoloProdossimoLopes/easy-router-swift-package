import Foundation
import Testing

@testable import EasyRouter

@MainActor
@Suite("RouterDestination")
struct RouterDestinationTests {
    @Test("should initialize with correct properties and hash value")
    func testShouldInitializeWithCorrectPropertiesAndHashValue() {
        let id = UUID()
        let route = RouteMock(id: id.uuidString)
        let sut = RouterDestination(route: route)

        #expect(sut.id == route.id)
        #expect(sut.hashValue == route.id.hashValue)
        #expect(sut.route.id == route.id)
    }

    @Test("should compare and hash destinations by route id")
    func testShouldCompareAndHashDestinationsByRouteId() {
        let first = RouterDestination(route: RouteMock(id: "same-id"))
        let second = RouterDestination(route: RouteMock(id: "same-id"))
        let other = RouterDestination(route: RouteMock(id: "other-id"))

        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
        #expect(first != other)
        #expect(Set([first, second]).count == 1)
    }
}
