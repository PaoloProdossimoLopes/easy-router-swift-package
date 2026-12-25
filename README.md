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
            RouterContext { router in
                HomeView()
            }
            .routerRegisterRoute(ProfileRoute())
        }
    }
}

struct HomeView: View {
    @Environment(Router.self) private var router

    var body: some View {
        Button("Open profile") {
            router.push(to: ProfileRoute().id)
        }
    }
}

struct ProfileRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(Text("Profile"))
    }
}
```

## Overview

**EasyRouter** wraps SwiftUI's `NavigationStack` in a single module. `RouterContext` creates an observable `Router`, injects it into the environment, and hosts the stack, sheet and full screen cover. Screens read the router from the environment, and `Route` values describe what each destination renders.

### ✨ Features

- **Stack navigation**: `push`, `pop`, `pop(toLastOccurrence:)`, `pop(toFirstOccurrence:)`, `popToRoot`, `replace` and `replaceRoot`.
- **Modals**: `present`, `presentFullScreen`, `dismiss` and `dismissAll`. Each modal has its own child router that inherits the registered routes.
- **Dynamic views**: create destinations inline with `push { ... }`, `present { ... }`, `replace { ... }` or `presentFullScreen { ... }`, with an optional stable `id`.
- **Deep linking**: parse deeplink URLs into any navigation operation, including `replaceAppRoot`.
- **App-wide reset**: `replaceAppRoot` swaps the root of the whole hierarchy; `returnToAppRoot` closes modals and clears stacks on the way back to the root.
- **Testable**: `Router` is an `open` class with overridable operations, so screens can be tested with a spy.

## Why use EasyRouter?

Without a router, every screen owns its own `NavigationPath`, sheet flags and full screen flags, and a deeplink needs to rebuild that state. With EasyRouter, screens call the injected `Router`, modals get a child router with the same routes, and a deeplink reuses the same navigation operations.

## Installation

### Swift Package Manager

In Xcode, add `https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git` as a package dependency starting at `0.1.0` and link `EasyRouter` to the app target.

For Swift Package Manager, add this dependency to `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git", from: "0.1.0")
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

The [agent guide](skills/easy-router-swift-package-guide/SKILL.md) explains where to place `RouterContext`, when to register a route or build a dynamic view, how to close modals and handle deeplinks, and how to test a screen with a router spy. From the consumer project, run

```sh
npx skills add PaoloProdossimoLopes/easy-router-swift-package --skill easy-router-swift-package-guide
```

For manual installation, copy the [skill folder](skills/easy-router-swift-package-guide/) into `.agents/skills/`. Install the Swift package separately.

## Examples

### 1. Define routes and navigate

A route's default `id` is its type name. Override `id` when the route carries parameters so each value has its own destination.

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
                router.push(to: ProfileRoute().id)
            }

            Button("Item 123") {
                router.push(to: DetailRoute(itemId: "123").id)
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
            RouterContext { router in
                HomeView()
            }
            .routerRegisterRoute(ProfileRoute())
            .routerRegisterRoute(DetailRoute(itemId: "123"))
        }
    }
}
```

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
                router.present(CheckoutRoute().id)
            }

            Button("Open full screen checkout") {
                router.presentFullScreen(CheckoutRoute().id)
            }
        }
    }
}
```

### 3. Build dynamic views inline

When the destination only exists at the call site, pass a view builder instead of registering a route. Give it an `id` if you need to navigate to the same destination again.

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

The URL host is the destination `id`; a missing or unknown style falls back to `push`. When the operation is fixed in code, call the explicit helpers instead: `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink`, `replaceAppRootDeeplink` and `openAppWithDeeplink`.

### 5. Replace the root or return to it

`replaceRoot(with:)` clears the stack and makes the registered route the root of the current context. `replaceAppRoot(with:)` does the same on the root router of the whole hierarchy, which is useful after login or logout. `returnToAppRoot()` closes modals and clears stacks on the way back to the root. Register `LoginRoute` at `RouterContext` before replacing the root.

```swift
struct SessionMenuView: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack {
            Button("Show login as app root") {
                router.replaceAppRoot(with: LoginRoute().id)
            }

            Button("Back to app root") {
                router.returnToAppRoot()
            }
        }
    }
}

struct LoginRoute: Route {
    func content(router: Router) -> AnyView {
        AnyView(Text("Login"))
    }
}
```

### 6. Test screens with a router spy

Subclass `Router` and override only the operations the test observes. Then inject the spy into the view or call the action directly.

```swift
import Testing
import EasyRouter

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

## Supported platforms

- iOS 18.0 and later.
- macOS 14.0 and later.
- Swift 6.2 or later.

The test target uses [ViewInspector](https://github.com/nalexn/ViewInspector) `0.10.3`; apps only link `EasyRouter`.

## Author

Created and maintained by [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes).
