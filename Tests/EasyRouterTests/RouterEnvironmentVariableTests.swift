import Testing
import SwiftUI

@testable import EasyRouter

@MainActor
@Suite("EnvironemntValues")
struct EnvironemntValuesTests {
    @Test("Init with nil router")
    func testInitNil() {
        let sut = EnvironmentValues()
        #expect(sut.router == nil)
    }

    @Test("router is accessable")
    func testPushToDestinationWithInitialized() {
        let destinationId = "any-random-id"
        let router = RouterMock()
        var sut = EnvironmentValues()
        sut.router = router

        sut.router?.push(to: destinationId)

        #expect(router.pushToDestinationIds == [destinationId])
    }
}
