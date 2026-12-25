[English](../README.md) · [Português (Brasil)](README.pt-BR.md) · **Español**

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyRouter

Navegación declarativa y segura en tipos para SwiftUI: apila pantallas, presenta hojas y modales a pantalla completa, reemplaza raíces y maneja deeplinks a través de un único router observable.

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

## Descripción general

**EasyRouter** envuelve el `NavigationStack` de SwiftUI en un solo módulo. `RouterContext` crea un `Router` observable, lo inyecta en el entorno y aloja la pila de navegación, la hoja y la cubierta a pantalla completa. Las pantallas leen el router del entorno y los valores `Route` describen lo que renderiza cada destino.

### ✨ Características

- **Navegación en pila**: `push`, `pop`, `pop(toLastOccurrence:)`, `pop(toFirstOccurrence:)`, `popToRoot`, `replace` y `replaceRoot`.
- **Modales**: `present`, `presentFullScreen`, `dismiss` y `dismissAll`. Cada modal tiene su propio router hijo, que hereda las rutas registradas.
- **Vistas dinámicas**: crea destinos en línea con `push { ... }`, `present { ... }`, `replace { ... }` o `presentFullScreen { ... }`, con un `id` estable opcional.
- **Deeplinks**: convierte URLs de deeplink en cualquier operación de navegación, incluido `replaceAppRoot`.
- **Reinicio en toda la app**: `replaceAppRoot` cambia la raíz de toda la jerarquía; `returnToAppRoot` cierra los modales y limpia las pilas en el camino de vuelta a la raíz.
- **Testeable**: `Router` es una clase `open` con operaciones sobrescribibles, así que las pantallas se pueden probar con un spy.

## ¿Por qué usar EasyRouter?

Sin un router, cada pantalla mantiene su propio `NavigationPath`, sus indicadores de hoja y de pantalla completa, y un deeplink debe reconstruir ese estado. Con EasyRouter, las pantallas llaman al `Router` inyectado, los modales reciben un router hijo con las mismas rutas y el deeplink reutiliza las mismas operaciones de navegación.

## Instalación

### Swift Package Manager

En Xcode, agrega `https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git` como dependencia del paquete a partir de `0.1.0` y vincula `EasyRouter` al target de la app.

Para Swift Package Manager, agrega esta dependencia a `Package.swift`.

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

El paquete requiere Swift 6.2 o posterior y es compatible con iOS 18 y macOS 14 o posteriores.

### Agentes de código

La [guía de agente](../skills/easy-router-swift-package-guide/SKILL.md) explica dónde colocar `RouterContext`, cuándo registrar una ruta o crear una vista dinámica, cómo cerrar modales y manejar deeplinks, y cómo probar una pantalla con un spy de router. En el proyecto consumidor, ejecuta

```sh
npx skills add PaoloProdossimoLopes/easy-router-swift-package --skill easy-router-swift-package-guide
```

Para instalación manual, copia la [carpeta de la skill](../skills/easy-router-swift-package-guide/) en `.agents/skills/`. Instala el paquete Swift por separado.

## Ejemplos

### 1. Define rutas y navega

El `id` predeterminado de una ruta es el nombre del tipo. Sobrescribe `id` cuando la ruta tenga parámetros, para que cada valor tenga su propio destino.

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

### 2. Presenta modales y ciérralos desde el router del modal

`present` abre una hoja y `presentFullScreen` abre una cubierta a pantalla completa. El contenido de un modal recibe su propio `Router` hijo; llama a `dismiss()` en ese router hijo para cerrar el modal actual, o a `dismissAll()` para cerrar todos los modales por encima de la raíz.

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

### 3. Crea vistas dinámicas en línea

Cuando el destino solo existe en el punto de llamada, pasa un view builder en lugar de registrar una ruta. Indica un `id` si necesitas navegar de nuevo al mismo destino.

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

### 4. Maneja deeplinks

Registra el esquema de URL en el `Info.plist` de la app dentro de `CFBundleURLTypes`. `RouterContext` reenvía `onOpenURL` a `openAppWithDeeplink`, y `openDeeplink` elige la presentación según el parámetro de consulta `presentation_style`.

```swift
router.openDeeplink("myapp://CheckoutRoute?presentation_style=sheet")
```

| `presentation_style` | Operación |
| --- | --- |
| `push` (predeterminado) | `push(to:)` |
| `sheet` | `present(_:)` |
| `full_screen` | `presentFullScreen(_:)` |
| `replace` | `replace(with:)` |
| `replace_root` | `replaceRoot(with:)` |
| `replace_app_root` | `replaceAppRoot(with:)` |

El host de la URL es el `id` del destino; un estilo ausente o desconocido usa `push`. Cuando la operación esté fija en el código, llama a los auxiliares explícitos: `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink`, `replaceAppRootDeeplink` y `openAppWithDeeplink`.

### 5. Reemplaza la raíz o vuelve a ella

`replaceRoot(with:)` limpia la pila y convierte la ruta registrada en la raíz del contexto actual. `replaceAppRoot(with:)` hace lo mismo en el router raíz de toda la jerarquía, lo que resulta útil después de iniciar o cerrar sesión. `returnToAppRoot()` cierra los modales y limpia las pilas en el camino de vuelta a la raíz. Registra `LoginRoute` en `RouterContext` antes de reemplazar la raíz.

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

### 6. Prueba pantallas con un spy de router

Hereda de `Router` y sobrescribe solo las operaciones que el test observa. Luego inyecta el spy en la pantalla o llama a la acción directamente.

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

## Plataformas compatibles

- iOS 18.0 o posterior.
- macOS 14.0 o posterior.
- Swift 6.2 o posterior.

El target de tests usa [ViewInspector](https://github.com/nalexn/ViewInspector) `0.10.3`; las apps solo vinculan `EasyRouter`.

## Autor

Creado y mantenido por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes).
