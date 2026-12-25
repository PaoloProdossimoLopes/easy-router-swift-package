---
name: easy-router-swift-package-guide
description: Use when integrating EasyRouter into a SwiftUI app, defining typed routes, navigating, registering routes, presenting modals, handling deeplinks, or testing screens that depend on the router.
---

# EasyRouter

## Place `RouterContext` at the app root

Link `EasyRouter` to the app target and wrap the root view in `RouterContext`. Descendants read the router with `@Environment(Router.self)`. Register routes on this same context only when you navigate to them by `id` or through deeplinks; typed navigation passes route instances directly.

```swift
import SwiftUI
import EasyRouter

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RouterContext { _ in
                HomeView()
            }
        }
    }
}

struct ProfileRoute: Route {
    let userId: String

    var id: String { "ProfileRoute-\(userId)" }

    func content(router: Router) -> AnyView {
        AnyView(Text("Profile \(userId)"))
    }
}

struct HomeView: View {
    @Environment(Router.self) private var router

    var body: some View {
        Button("Profile") {
            router.push(ProfileRoute(userId: "123"))
        }
    }
}
```

## Give parameterized routes a unique `id`

A route's default `id` is its type name. When a route stores parameters, override `id` so each value is its own destination. Because `route.id` is the destination identity, it must uniquely identify the route parameters; callers do not need to generate manual UUIDs.

```swift
struct DetailRoute: Route {
    let itemId: String

    var id: String { "DetailRoute-\(itemId)" }

    func content(router: Router) -> AnyView {
        AnyView(Text("Item \(itemId)"))
    }
}

// Later, from a view:
router.push(DetailRoute(itemId: "123"))
```

Two instances of the same route type with different ids can be pushed onto the same stack. Typed navigation does not add the route to `registeredRoutes`.

## Register only when navigating by `id`

Register an instance on `RouterContext` when the destination is reached by `id`, a deeplink, or an id-based operation. Navigating to an unregistered `id` is a no-op.

```swift
RouterContext { _ in
    HomeView()
}
.routerRegisterRoute(DetailRoute(itemId: "123"))

// Later, from a view:
router.push(to: DetailRoute(itemId: "123").id)
```

Registering a route with an `id` that is already registered replaces the previous route, so the latest content is used and `registeredRoutes` does not accumulate duplicates.

## Choose the navigation operation

Call operations on the injected router. Prefer the typed overloads for navigation from code; the id-based overloads remain for registered routes and deeplinks.

| Goal | Typed call | Id-based call |
| --- | --- | --- |
| Push a route | `router.push(ProfileRoute())` | `router.push(to: ProfileRoute().id)` |
| Go back one screen | `router.pop()` | `router.pop()` |
| Go back to an earlier occurrence | `router.pop(toLastOccurrence: id)` or `router.pop(toFirstOccurrence: id)` | same |
| Clear the stack | `router.popToRoot()` | same |
| Replace the stack | `router.replace(with: DetailRoute(itemId: "123"))` | `router.replace(with: DetailRoute(itemId: "123").id)` |
| Present a sheet | `router.present(CheckoutRoute())` | `router.present(CheckoutRoute().id)` |
| Present a full screen modal | `router.presentFullScreen(CheckoutRoute())` | `router.presentFullScreen(CheckoutRoute().id)` |
| Replace the current context root | `router.replaceRoot(with: LoginRoute())` | `router.replaceRoot(with: LoginRoute().id)` |
| Replace the app root | `router.replaceAppRoot(with: LoginRoute())` | `router.replaceAppRoot(with: LoginRoute().id)` |
| Close modals and stacks back to the root | `router.returnToAppRoot()` | same |

## Close modals from the modal's own router

`present` opens a sheet and `presentFullScreen` opens a full screen cover. Their content receives a child router whose parent is the presenting router, and that child inherits the registered routes. Calling `dismiss()` on the root router does nothing; call it on the child router passed to the modal content. `dismissAll()` closes every modal above the root.

```swift
struct CheckoutRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(
            VStack {
                Text("Checkout")

                Button("Close") {
                    router.dismiss()
                }
            }
        )
    }
}

Button("Open checkout") {
    router.present(CheckoutRoute())
}
```

The typed `router.present(CheckoutRoute())` and `router.presentFullScreen(CheckoutRoute())` overloads wrap the route with `makePresentDestination`, so its `content(router:)` receives the same child router.

## Build a dynamic view when the destination only exists at the call site

Use the closure-based overloads for view-local content instead of creating a route. Pass an explicit `id` when the same destination must be reachable again. Reusing an explicit `id` updates the registered route to the newest content, while an automatic UUID is not added to `registeredRoutes`.

```swift
Button("Push detail") {
    router.push(id: "item-detail") { detailRouter in
        VStack {
            Text("Item detail")

            Button("Back") {
                detailRouter.pop()
            }
        }
    }
}
```

`present`, `presentFullScreen`, `replace`, `replaceRoot` and `replaceAppRoot` accept the same closure form.

## Handle deeplinks through registered ids

Declare the URL scheme in the app's `Info.plist` under `CFBundleURLTypes`. `RouterContext` already forwards `onOpenURL` to `openAppWithDeeplink`, so an incoming URL resets the current presentation and opens its destination. The URL host is the destination `id`, and the `presentation_style` query chooses the operation.

```swift
router.openDeeplink("myapp://DetailRoute-123?presentation_style=sheet")
```

| `presentation_style` | Operation |
| --- | --- |
| `push` (default) | `push(to:)` |
| `sheet` | `present(_:)` |
| `full_screen` | `presentFullScreen(_:)` |
| `replace` | `replace(with:)` |
| `replace_root` | `replaceRoot(with:)` |
| `replace_app_root` | `replaceAppRoot(with:)` |

Use `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink` or `replaceAppRootDeeplink` when the operation is fixed in code. Avoid spaces and slashes in ids used as deeplink hosts, and keep ids unique per parameterized route.

## Test a screen with a `Router` spy

`Router` is an `open` class, so a test can subclass it and override only the operations it observes, including the typed navigation methods. Annotate the spy and the test with `@MainActor` and import the app module under test.

```swift
import Testing
import EasyRouter
@testable import MyApp

@MainActor
final class RouterSpy: Router {
    private(set) var pushedRoutes: [any Route] = []

    override func push<R: Route>(_ route: R) {
        pushedRoutes.append(route)
    }
}

@MainActor
@Test("Home pushes the profile route")
func homePushesProfile() {
    let router = RouterSpy()

    router.push(ProfileRoute(userId: "123"))

    let route = router.pushedRoutes.first as? ProfileRoute
    #expect(route?.userId == "123")
}
```
