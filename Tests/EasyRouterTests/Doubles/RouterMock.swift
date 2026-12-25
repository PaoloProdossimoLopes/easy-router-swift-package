@testable import EasyRouter

final class RouterMock: Router {
    private(set) var pushToDestinationIds = [String]()
    private(set) var inheritFromParents = [Router]()
    private(set) var registerRoutes = [any Route]()

    override func push(to destinationId: String) {
        pushToDestinationIds.append(destinationId)
    }

    override func inherit(from parent: Router) {
        inheritFromParents.append(parent)
    }

    override func registerRoute(_ route: any Route) {
        registerRoutes.append(route)
    }
}
