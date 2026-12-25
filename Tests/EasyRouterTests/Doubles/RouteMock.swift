@testable import EasyRouter

import SwiftUI

final class RouteMock: @MainActor Route {
    let id: String

    private(set) var routes = [Router]()

    init(id: String) {
        self.id = id
    }

    func content(router: Router) -> AnyView {
        routes.append(router)
        return AnyView(EmptyView())
    }
}
