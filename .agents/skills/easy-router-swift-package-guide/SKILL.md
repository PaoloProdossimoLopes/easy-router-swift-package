---
name: easy-router-swift-package-guide
description: Use when integrating EasyRouter into a SwiftUI app, registering routes, navigating, presenting modals, handling deeplinks, or testing screens that depend on the router.
---

# EasyRouter

## Place `RouterContext` at the app root

Link `EasyRouter` to the app target and wrap the root view in `RouterContext`. Register every route that is navigated to by `id` on this same context. Descendants read the router with `@Environment(Router.self)`.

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
            .routerRegisterRoute(ProfileRoute())
        }
    }
}

struct ProfileRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(Text("Profile"))
    }
}

struct HomeView: View {
    @Environment(Router.self) private var router

    var body: some View {
        Button("Profile") {
            router.push(to: ProfileRoute().id)
        }
    }
}
```

A route's default `id` is its type name, so read it from an instance such as `ProfileRoute().id`.

## Give parameterized routes a custom `id`

When a route stores parameters, override `id` so each value is its own destination, register one instance per value on `RouterContext`, and navigate with the same value.

```swift
struct DetailRoute: Route {
    let itemId: String

    var id: String { "DetailRoute-\(itemId)" }

    func content(router: Router) -> AnyView {
        AnyView(Text("Item \(itemId)"))
    }
}

RouterContext { _ in
    HomeView()
}
.routerRegisterRoute(DetailRoute(itemId: "123"))

// Later, from a view:
router.push(to: DetailRoute(itemId: "123").id)
```

## Choose the navigation operation

Call operations on the injected router. They are no-ops when the destination `id` is not registered.

| Goal | Call |
| --- | --- |
| Push a registered route | `router.push(to: ProfileRoute().id)` |
| Go back one screen | `router.pop()` |
| Go back to an earlier occurrence | `router.pop(toLastOccurrence: id)` or `router.pop(toFirstOccurrence: id)` |
| Clear the stack | `router.popToRoot()` |
| Replace the stack | `router.replace(with: HomeRoute().id)` |
| Replace the current context root | `router.replaceRoot(with: LoginRoute().id)` |
| Replace the app root | `router.replaceAppRoot(with: LoginRoute().id)` |
| Close modals and stacks back to the root | `router.returnToAppRoot()` |

## Close modals from the modal's own router

`present` opens a sheet and `presentFullScreen` opens a full screen cover. Their content receives a child router whose parent is the presenting router, and that child inherits the registered routes. Calling `dismiss()` on the root router does nothing; call it on the child router passed to the modal content. `dismissAll()` closes every modal above the root.

```swift
Button("Open checkout") {
    router.present { modalRouter in
        VStack {
            Text("Checkout")

            Button("Close") {
                modalRouter.dismiss()
            }
        }
    }
}
```

Use `router.present(CheckoutRoute().id)` or `router.presentFullScreen(CheckoutRoute().id)` when the modal content is a registered route; its `content(router:)` receives the same child router.

## Build a dynamic view when the destination only exists at the call site

Use the closure-based overloads for view-local content instead of registering a route. Pass an explicit `id` when the same destination must be reachable again.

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

`present`, `presentFullScreen`, `replace` and `replaceAppRoot` accept the same closure form.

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

Use `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink` or `replaceAppRootDeeplink` when the operation is fixed in code. Avoid spaces and slashes in ids used as deeplink hosts.

## Test a screen with a `Router` spy

`Router` is an `open` class, so a test can subclass it and override only the operations it observes. Annotate the spy and the test with `@MainActor` and import the app module under test.

```swift
import Testing
import EasyRouter
@testable import MyApp

@MainActor
final class RouterSpy: Router {
    private(set) var pushedIds: [String] = []

    override func push(to destinationId: String) {
        pushedIds.append(destinationId)
    }
}

@MainActor
@Test("Home pushes the profile route")
func homePushesProfile() {
    let router = RouterSpy()

    router.push(to: ProfileRoute().id)

    #expect(router.pushedIds == ["ProfileRoute"])
}
```
