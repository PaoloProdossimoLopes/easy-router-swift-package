@testable import EasyRouter

import SwiftUI

final class ModelRouteMock: @MainActor Route {
    let id: String
    let model: String
    private(set) var receivedRouters = [Router]()

    init(id: String, model: String) {
        self.id = id
        self.model = model
    }

    func content(router: Router) -> AnyView {
        receivedRouters.append(router)
        return AnyView(EmptyView())
    }
}
