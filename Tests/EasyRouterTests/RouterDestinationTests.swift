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
}
