import SwiftUI

@testable import EasyRouter

@Observable
class ContentViewSpy {
    var environmentVariableRouterSpy: Router?
    var environmentClassRouterSpy: Router?
}

struct ContentViewMock: View {
    @Environment(\.router) private var environmentVariableRouter
    @Environment(Router.self) private var environmentClassRouter
    var spy = ContentViewSpy()
    var onAppear: () -> Void = {}

    var body: some View {
        EmptyView()
            .onAppear {
                spy.environmentVariableRouterSpy = environmentVariableRouter
                spy.environmentClassRouterSpy = environmentClassRouter
                onAppear()
            }
    }
}
