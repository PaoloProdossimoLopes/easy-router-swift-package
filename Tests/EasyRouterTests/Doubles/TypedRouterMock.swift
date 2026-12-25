@testable import EasyRouter

final class TypedRouterMock: Router {
    private(set) var pushedRoutes = [any Route]()
    private(set) var presentedRoutes = [any Route]()
    private(set) var presentedFullScreenRoutes = [any Route]()
    private(set) var replacedRoutes = [any Route]()
    private(set) var replacedRootRoutes = [any Route]()
    private(set) var replacedAppRootRoutes = [any Route]()

    override func push<R: Route>(_ route: R) {
        pushedRoutes.append(route)
    }

    override func present<R: Route>(_ route: R) {
        presentedRoutes.append(route)
    }

    override func presentFullScreen<R: Route>(_ route: R) {
        presentedFullScreenRoutes.append(route)
    }

    override func replace<R: Route>(with route: R) {
        replacedRoutes.append(route)
    }

    override func replaceRoot<R: Route>(with route: R) {
        replacedRootRoutes.append(route)
    }

    override func replaceAppRoot<R: Route>(with route: R) {
        replacedAppRootRoutes.append(route)
    }
}
