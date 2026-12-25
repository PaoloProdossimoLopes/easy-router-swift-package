**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyRouter

Type-safe, declarative navigation for SwiftUI: push screens, present sheets and full screen modals, replace roots, and handle deeplinks through one observable router.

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

struct HomeView: View {
    @Environment(Router.self) private var router

    var body: some View {
        Button("Open profile") {
            router.push(ProfileRoute(userId: "123"))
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
```

## Overview

**EasyRouter** wraps SwiftUI's `NavigationStack` in a single module. `RouterContext` creates an observable `Router`, injects it into the environment, and hosts the stack, sheet and full screen cover. Screens read the router from the environment, and `Route` values describe what each destination renders.

Routes can be passed directly to the typed navigation methods, or registered on `RouterContext` when they are navigated to by `id` or through deeplinks. A route's `id` identifies its destination, so parameterized routes must return an `id` that uniquely identifies their parameters.

### ✨ Features

- **Typed navigation**: call `push`, `present`, `presentFullScreen`, `replace`, `replaceRoot` and `replaceAppRoot` with a `Route` value directly. No manual registration or UUID is needed at the call site.
- **Stack navigation**: `push`, `pop`, `pop(toLastOccurrence:)`, `pop(toFirstOccurrence:)`, `popToRoot`, `replace` and `replaceRoot`.
- **Modals**: `present`, `presentFullScreen`, `dismiss` and `dismissAll`. Each modal has its own child router that inherits the registered routes.
- **Dynamic views**: create destinations inline with `push { ... }`, `present { ... }`, `replace { ... }` or `presentFullScreen { ... }`, with an optional stable `id`. An explicit `id` updates any existing registration with that `id`; an automatic UUID is not registered.
- **Deep linking**: parse deeplink URLs into any navigation operation, including `replaceAppRoot`.
- **App-wide reset**: `replaceAppRoot` swaps the root of the whole hierarchy; `returnToAppRoot` closes modals and clears stacks on the way back to the root.
- **Testable**: `Router` is an `open` class with overridable operations, including the typed navigation methods, so screens can be tested with a spy.

## Why use EasyRouter?

Without a router, every screen owns its own `NavigationPath`, sheet flags and full screen flags, and a deeplink needs to rebuild that state. With EasyRouter, screens call the injected `Router`, modals get a child router with the same routes, and a deeplink reuses the same navigation operations.

## Installation

### Swift Package Manager

In Xcode, add `https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git` as a package dependency starting at `0.2.0` and link `EasyRouter` to the app target.

For Swift Package Manager, add this dependency to `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git", from: "0.2.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "EasyRouter", package: "easy-router-swift-package")
        ]
    )
]
```

The package requires Swift 6.2 or later and supports iOS 18 and macOS 14 and later.

### Coding agents

The [agent guide](skills/easy-router-swift-package-guide/SKILL.md) explains where to place `RouterContext`, when to use typed routes, register a route, or build a dynamic view, how to close modals and handle deeplinks, and how to test a screen with a router spy. From the consumer project, run

```sh
npx skills add PaoloProdossimoLopes/easy-router-swift-package --skill easy-router-swift-package-guide
```

For manual installation, copy the [skill folder](skills/easy-router-swift-package-guide/) into `.agents/skills/`. Install the Swift package separately.

## Examples

### 1. Define routes and navigate with typed routes

A route's default `id` is its type name. Override `id` when the route carries parameters so each value has its own destination. Because `route.id` is the destination identity, it must uniquely identify the route parameters; callers do not need to generate manual UUIDs.

```swift
import SwiftUI
import EasyRouter

struct ProfileRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(Text("Profile"))
    }
}

struct DetailRoute: Route {
    let itemId: String

    var id: String { "DetailRoute-\(itemId)" }

    func content(router: Router) -> AnyView {
        AnyView(Text("Item \(itemId)"))
    }
}

struct HomeView: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack {
            Button("Profile") {
                router.push(ProfileRoute())
            }

            Button("Item 123") {
                router.push(DetailRoute(itemId: "123"))
            }

            Button("Back") {
                router.pop()
            }
        }
    }
}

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
```

Typed navigation appends the route instance directly, so the destination renders the exact model that was pushed and the route is not added to `registeredRoutes`. You can push two instances of the same route type with different ids in the same stack. Register routes on `RouterContext` only when you navigate by `id`, use deeplinks, or call the id-based overloads.

### 2. Present modals and close them from the modal's router

`present` opens a sheet and `presentFullScreen` opens a full screen cover. The content of a modal receives its own child `Router`; call `dismiss()` on that child router to close the current modal, or `dismissAll()` to close every modal above the root.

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

struct CartView: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack {
            Button("Open checkout") {
                router.present(CheckoutRoute())
            }

            Button("Open full screen checkout") {
                router.presentFullScreen(CheckoutRoute())
            }
        }
    }
}
```

The typed `present(_:)` and `presentFullScreen(_:)` overloads wrap the route with `makePresentDestination`, so the modal content receives a child router whose parent is the presenting router.

### 3. Build dynamic views inline

When the destination only exists at the call site, pass a view builder instead of creating a route. Give it an `id` if you need to navigate to the same destination again. Reusing an explicit `id` replaces the previously registered route with the newest content, while a route with an automatic UUID is not registered in `registeredRoutes`.

```swift
struct DynamicMenuView: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack {
            Button("Push detail") {
                router.push(id: "item-detail") { router in
                    VStack {
                        Text("Item detail")

                        Button("Back") {
                            router.pop()
                        }
                    }
                }
            }

            Button("Present sheet") {
                router.present { router in
                    Button("Close") {
                        router.dismiss()
                    }
                }
            }
        }
    }
}
```

### 4. Handle deeplinks

Register the URL scheme in the app's `Info.plist` under `CFBundleURLTypes`. `RouterContext` forwards `onOpenURL` to `openAppWithDeeplink`, and `openDeeplink` picks the presentation from the `presentation_style` query parameter.

```swift
router.openDeeplink("myapp://CheckoutRoute?presentation_style=sheet")
```

| `presentation_style` | Operation |
| --- | --- |
| `push` (default) | `push(to:)` |
| `sheet` | `present(_:)` |
| `full_screen` | `presentFullScreen(_:)` |
| `replace` | `replace(with:)` |
| `replace_root` | `replaceRoot(with:)` |
| `replace_app_root` | `replaceAppRoot(with:)` |

The URL host is the destination `id`; a missing or unknown style falls back to `push`. Keep ids registered on `RouterContext` and unique per parameterized route so deeplinks resolve to the right destination. When the operation is fixed in code, call the explicit helpers instead: `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink`, `replaceAppRootDeeplink` and `openAppWithDeeplink`.

### 5. Replace the root or return to it

`replaceRoot(with:)` clears the stack and makes the route the root of the current context. `replaceAppRoot(with:)` does the same on the root router of the whole hierarchy, closing modals along the way, which is useful after login or logout. Both operations have typed overloads that store the route instance directly without registration, and keep the id-based overloads for registered routes and deeplinks. `returnToAppRoot()` closes modals and clears stacks on the way back to the root.

```swift
struct LoginRoute: Route {
    let redirectTo: String

    var id: String { "LoginRoute-\(redirectTo)" }

    func content(router: Router) -> AnyView {
        AnyView(Text("Login"))
    }
}

struct SessionMenuView: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack {
            Button("Show login as app root") {
                router.replaceAppRoot(with: LoginRoute(redirectTo: "home"))
            }

            Button("Back to app root") {
                router.returnToAppRoot()
            }
        }
    }
}
```

### 6. Test screens with a router spy

Subclass `Router` and override only the operations the test observes. Typed navigation methods are `open`, so the spy can record route values directly. Then inject the spy into the view or call the action directly.

```swift
import Testing
import EasyRouter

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

## Supported platforms

- iOS 18.0 and later.
- macOS 14.0 and later.
- Swift 6.2 or later.

The test target uses [ViewInspector](https://github.com/nalexn/ViewInspector) `0.10.3`; apps only link `EasyRouter`.

## Author

Created and maintained by [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes).
