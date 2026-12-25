# Router Package

A type-safe and declarative routing system for SwiftUI, offering complete programmatic navigation with support for navigation stacks, modals, and complex hierarchies.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Installation](#installation)
- [Quick Start Guide](#quick-start-guide)
- [Core Components](#core-components)
- [Navigation Types](#navigation-types)
- [Advanced Examples](#advanced-examples)
- [Best Practices](#best-practices)

## 🎯 Overview

Router Package is a complete routing solution for SwiftUI applications that enables full programmatic control over navigation, eliminating the need to manually manage navigation states and modal presentation.

### Why use this Router?

- ✅ **Type-Safe**: Protocol-based navigation ensures compile-time safety
- ✅ **Declarative**: SwiftUI-friendly syntax with ViewBuilders
- ✅ **Flexible**: Supports pre-registered routes and dynamic navigation
- ✅ **Hierarchical**: Automatically manages parent/child hierarchies for modals
- ✅ **Observable**: Automatic UI updates using `@Observable`
- ✅ **Complete**: Push, pop, present, dismiss, replace and much more

## ✨ Features

### Stack Navigation
- Push new screens
- Simple or targeted pop (first/last occurrence)
- Replace entire stacks
- Pop to root

### Modal Presentation
- Traditional modal sheets
- Full screen covers
- Individual or cascading dismiss
- Automatic route inheritance in modals

### Advanced Operations
- Context root replacement
- Entire app root replacement
- Return to root through multiple modals
- Dynamic navigation without pre-registration

## 📦 Installation

### Swift Package Manager (when available)

```swift
dependencies: [
    .package(url: "https://github.com/your-username/router-package.git", from: "1.0.0")
]
```

### Manual (current)

Copy the `Package` folder to your Xcode project.

## 🚀 Quick Start Guide

### 1. Setup Router in App

```swift
import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RouterContext { router in
                HomeView()
            }
            .routerRegisterRoute(ProfileRoute())
            .routerRegisterRoute(SettingsRoute())
        }
    }
}
```

### 2. Create a Route

```swift
struct ProfileRoute: Routable {
    func content(router: Router) -> AnyView {
        AnyView(ProfileView())
    }
}
```

### 3. Navigate

```swift
struct HomeView: View {
    @Environment(Router.self) private var router
    
    var body: some View {
        VStack {
            Button("View Profile") {
                router.push(to: ProfileRoute.id)
            }
            
            Button("Modal Settings") {
                router.present(to: SettingsRoute.id)
            }
        }
    }
}
```

## 🧩 Core Components

### `Router`

Main class that manages all navigation. It's observable and automatically updates the UI.

**Public Properties:**
- `navigationStackDestination`: Array with the current navigation stack
- `modalSheetDestination`: Current modal sheet destination (if any)
- `modalFullScreenDestination`: Current full screen modal destination (if any)

### `RouterContext`

View wrapper that creates and configures the navigation environment.

```swift
RouterContext { router in
    ContentView()
}
.routerRegisterRoute(MyRoute())
```

### `Routable`

Protocol that defines a navigable route.

```swift
protocol Routable: Identifiable {
    var id: String { get }
    func content(router: Router) -> AnyView
}
```

### `RouterDestination`

Internal struct that encapsulates navigation destinations. Conforms to `Hashable` and `Identifiable`.

### `EnvironmentValues.router`

Extension that allows accessing the router via SwiftUI's environment.

```swift
@Environment(\.router) var router
// or
@Environment(Router.self) private var router
```

## 🗺️ Navigation Types

### 1. Push (Stack Navigation)

#### With registered route
```swift
router.push(to: DetailRoute.id)
```

#### With dynamic view
```swift
router.push {
    DetailView(item: selectedItem)
}
```

#### With router access
```swift
router.push { router in
    DetailView(onDelete: {
        router.pop()
    })
}
```

### 2. Present (Modal Sheet)

#### Simple modal
```swift
router.present {
    SettingsView()
}
```

#### Modal with internal navigation
```swift
router.present { router in
    NavigationView {
        SettingsList()
    }
}
```

### 3. Present Full Screen

```swift
router.presentFullScreen { router in
    OnboardingFlowView(onComplete: {
        router.dismiss()
    })
}
```

### 4. Pop (Go Back)

#### Simple pop
```swift
router.pop()
```

#### Pop to specific route
```swift
router.pop(toLastOccurrence: HomeRoute.id)
router.pop(toFirstOccurrence: HomeRoute.id)
```

#### Pop to root
```swift
router.popToRoot()
```

### 5. Replace

#### Replace entire stack
```swift
router.replace(with: SuccessRoute.id)
```

#### Replace context root
```swift
router.replaceRoot(with: MainRoute.id)
```

#### Replace application root
```swift
router.replaceAppRoot(with: LoginRoute.id)
```

### 6. Dismiss (Close Modals)

#### Close current modal
```swift
router.dismiss()
```

#### Close all modals
```swift
router.dismissAll()
```

## 💡 Advanced Examples

### Login/Logout Flow

```swift
// After successful login
func handleLogin() {
    authenticateUser()
    router.replaceAppRoot(with: HomeRoute.id)
}

// Logout
func handleLogout() {
    clearUserSession()
    router.replaceAppRoot(with: LoginRoute.id)
}
```

### Routes with Parameters

```swift
struct ProductDetailRoute: Routable {
    let productId: String
    
    var id: String {
        "ProductDetail-\(productId)"
    }
    
    func content(router: Router) -> AnyView {
        AnyView(
            ProductDetailView(productId: productId)
        )
    }
}

// Register
.routerRegisterRoute(ProductDetailRoute(productId: "123"))

// Navigate
router.push(to: "ProductDetail-123")
```

### Conditional Navigation

```swift
Button("Next") {
    if userIsAuthenticated {
        router.push(to: DashboardRoute.id)
    } else {
        router.present(to: LoginRoute.id)
    }
}
```

### Deep Linking

```swift
func handleDeepLink(url: URL) {
    // Clear current navigation
    router.returnToAppRoot()
    
    // Navigate to deep link
    if let productId = extractProductId(from: url) {
        router.push(to: "ProductDetail-\(productId)")
    }
}
```

### Modal with Complex Navigation

```swift
router.present { router in
    RouterContext(inheritFrom: router) { modalRouter in
        NavigationView {
            CheckoutStartView()
        }
    }
    .routerRegisterRoute(PaymentRoute())
    .routerRegisterRoute(ConfirmationRoute())
}
```

### Multi-step Flow

```swift
struct OnboardingCoordinator {
    let router: Router
    
    func start() {
        router.push(id: "onboarding-1") { router in
            OnboardingStep1(onNext: { showStep2(router) })
        }
    }
    
    func showStep2(_ router: Router) {
        router.push(id: "onboarding-2") { router in
            OnboardingStep2(onNext: { showStep3(router) })
        }
    }
    
    func showStep3(_ router: Router) {
        router.push(id: "onboarding-3") { router in
            OnboardingStep3(onComplete: { complete(router) })
        }
    }
    
    func complete(_ router: Router) {
        saveOnboardingCompleted()
        router.replaceAppRoot(with: HomeRoute.id)
    }
}
```

## 📚 Best Practices

### 1. Register Routes at Startup

```swift
// ✅ GOOD: Register all routes at root
RouterContext { router in
    ContentView()
}
.routerRegisterRoute(HomeRoute())
.routerRegisterRoute(ProfileRoute())
.routerRegisterRoute(SettingsRoute())

// ❌ AVOID: Register routes dynamically during navigation
```

### 2. Use Consistent IDs

```swift
// ✅ GOOD: Static ID for simple routes
struct HomeRoute: Routable {
    // Uses default id: "ModuleName.HomeRoute"
}

// ✅ GOOD: Custom ID for routes with parameters
struct DetailRoute: Routable {
    let itemId: String
    var id: String { "DetailRoute-\(itemId)" }
}
```

### 3. Prefer Registered Routes for Main Screens

```swift
// ✅ GOOD: For main and reusable screens
struct MainRoute: Routable { ... }
router.push(to: MainRoute.id)

// ✅ GOOD: Dynamic navigation for unique/temporary screens
router.push {
    ConfirmationDialog(message: "Are you sure?")
}
```

### 4. Manage Navigation State

```swift
// ✅ GOOD: Router manages navigation
@Environment(Router.self) private var router
router.push(to: NextRoute.id)

// ❌ AVOID: Mixing @State booleans with Router
@State private var isShowingDetail = false
```

### 5. Use `replaceAppRoot` for Global State Changes

```swift
// ✅ GOOD: Login/Logout
router.replaceAppRoot(with: LoginRoute.id)

// ❌ AVOID: Multiple pushes to simulate root change
router.popToRoot()
router.push(to: LoginRoute.id)
```

### 6. Modal Cleanup on Errors

```swift
func handleError(_ error: Error) {
    router.dismissAll()
    router.present {
        ErrorView(error: error)
    }
}
```

### 7. Test Navigation

```swift
// Create a test router
let testRouter = Router()
testRouter.registerRoute(MockRoute())

// Verify the stack
XCTAssertEqual(testRouter.navigationStackDestination.count, 0)
testRouter.push(to: MockRoute.id)
XCTAssertEqual(testRouter.navigationStackDestination.count, 1)
```

## 🎨 Architecture Patterns

### Coordinator Pattern

```swift
protocol Coordinator {
    var router: Router { get }
    func start()
}

class AuthCoordinator: Coordinator {
    let router: Router
    
    init(router: Router) {
        self.router = router
    }
    
    func start() {
        router.present(to: LoginRoute.id)
    }
    
    func showSignUp() {
        router.push(to: SignUpRoute.id)
    }
    
    func completeAuth() {
        router.dismiss()
        NotificationCenter.default.post(name: .didAuthenticate, object: nil)
    }
}
```

### MVVM with Router

```swift
@Observable
class ProductListViewModel {
    let router: Router
    
    init(router: Router) {
        self.router = router
    }
    
    func selectProduct(_ product: Product) {
        router.push { router in
            ProductDetailView(product: product, router: router)
        }
    }
}
```

## 🔧 Troubleshooting

### Router is not accessible via Environment

**Problem:** `@Environment(Router.self)` returns nil or error

**Solution:** Make sure your view is inside a `RouterContext`

```swift
// ✅ Correct
RouterContext { router in
    MyView() // Can access router via @Environment
}

// ❌ Incorrect
MyView() // Without RouterContext, router will be nil
```

### Navigation doesn't happen

**Problem:** `router.push(to: "RouteId")` doesn't navigate

**Solution:** Verify that the route was registered

```swift
.routerRegisterRoute(MyRoute())
```

### Modal doesn't close

**Problem:** `router.dismiss()` doesn't close the modal

**Solution:** Call dismiss on the modal's router, not the parent

```swift
// In modal context
router.present { modalRouter in
    ModalView(onClose: {
        modalRouter.dismiss() // ✅ Correct
    })
}
```

## 📄 License

(Add license as needed)

## 🤝 Contributing

(Add contribution guidelines)

## 📞 Support

(Add contact/issues information)
