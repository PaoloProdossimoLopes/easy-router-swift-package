[English](../README.md) · **Português (Brasil)** · [Español](README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-router-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyRouter

Navegação declarativa e segura em tipos para SwiftUI: empilhe telas, apresente sheets e modais em tela cheia, substitua raízes e trate deeplinks por meio de um único router observável.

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

## Visão geral

O **EasyRouter** envolve o `NavigationStack` do SwiftUI em um único módulo. O `RouterContext` cria um `Router` observável, o injeta no environment e hospeda a pilha de navegação, o sheet e o full screen cover. As telas leem o router do environment, e valores `Route` descrevem o que cada destino renderiza.

### ✨ Recursos

- **Navegação em pilha**: `push`, `pop`, `pop(toLastOccurrence:)`, `pop(toFirstOccurrence:)`, `popToRoot`, `replace` e `replaceRoot`.
- **Modais**: `present`, `presentFullScreen`, `dismiss` e `dismissAll`. Cada modal tem seu próprio router filho, que herda as rotas registradas.
- **Views dinâmicas**: crie destinos inline com `push { ... }`, `present { ... }`, `replace { ... }` ou `presentFullScreen { ... }`, com um `id` estável opcional.
- **Deeplinks**: converta URLs de deeplink em qualquer operação de navegação, inclusive `replaceAppRoot`.
- **Reset no app inteiro**: `replaceAppRoot` troca a raiz de toda a hierarquia; `returnToAppRoot` fecha os modais e limpa as pilhas no caminho de volta até a raiz.
- **Testável**: `Router` é uma classe `open` com operações sobrescrevíveis, então telas podem ser testadas com um spy.

## Por que usar o EasyRouter?

Sem um router, cada tela mantém seu próprio `NavigationPath`, flags de sheet e flags de tela cheia, e um deeplink precisa reconstruir esse estado. Com o EasyRouter, as telas chamam o `Router` injetado, os modais recebem um router filho com as mesmas rotas e o deeplink reutiliza as mesmas operações de navegação.

## Instalação

### Swift Package Manager

No Xcode, adicione `https://github.com/PaoloProdossimoLopes/easy-router-swift-package.git` como dependência de pacote a partir de `0.1.0` e vincule `EasyRouter` ao target do app.

Para o Swift Package Manager, adicione esta dependência ao `Package.swift`.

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

O pacote exige Swift 6.2 ou posterior e suporta iOS 18 e macOS 14 ou posteriores.

### Agentes de código

O [guia de agente](../skills/easy-router-swift-package-guide/SKILL.md) explica onde colocar o `RouterContext`, quando registrar uma rota ou criar uma view dinâmica, como fechar modais e tratar deeplinks, e como testar uma tela com um spy de router. No projeto consumidor, execute

```sh
npx skills add PaoloProdossimoLopes/easy-router-swift-package --skill easy-router-swift-package-guide
```

Para instalação manual, copie a [pasta da skill](../skills/easy-router-swift-package-guide/) para `.agents/skills/`. Instale o pacote Swift separadamente.

## Exemplos

### 1. Defina rotas e navegue

O `id` padrão de uma rota é o nome do tipo. Sobrescreva `id` quando a rota tiver parâmetros, para que cada valor tenha seu próprio destino.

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

### 2. Apresente modais e feche-os pelo router do modal

`present` abre um sheet e `presentFullScreen` abre um full screen cover. O conteúdo de um modal recebe seu próprio `Router` filho; chame `dismiss()` nesse router filho para fechar o modal atual, ou `dismissAll()` para fechar todos os modais acima da raiz.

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

### 3. Crie views dinâmicas inline

Quando o destino só existe no ponto de chamada, passe um view builder em vez de registrar uma rota. Informe um `id` se precisar navegar para o mesmo destino novamente.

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

### 4. Trate deeplinks

Registre o esquema de URL no `Info.plist` do app em `CFBundleURLTypes`. O `RouterContext` encaminha `onOpenURL` para `openAppWithDeeplink`, e `openDeeplink` escolhe a apresentação pelo parâmetro de consulta `presentation_style`.

```swift
router.openDeeplink("myapp://CheckoutRoute?presentation_style=sheet")
```

| `presentation_style` | Operação |
| --- | --- |
| `push` (padrão) | `push(to:)` |
| `sheet` | `present(_:)` |
| `full_screen` | `presentFullScreen(_:)` |
| `replace` | `replace(with:)` |
| `replace_root` | `replaceRoot(with:)` |
| `replace_app_root` | `replaceAppRoot(with:)` |

O host da URL é o `id` do destino; um estilo ausente ou desconhecido usa `push`. Quando a operação estiver fixa no código, chame os auxiliares explícitos: `pushToDeeplink`, `presentToDeeplink`, `presentFullScreenToDeeplink`, `replaceToDeeplink`, `replaceRootDeeplink`, `replaceAppRootDeeplink` e `openAppWithDeeplink`.

### 5. Substitua a raiz ou volte para ela

`replaceRoot(with:)` limpa a pilha e torna a rota registrada a raiz do contexto atual. `replaceAppRoot(with:)` faz o mesmo no router raiz de toda a hierarquia, o que é útil após login ou logout. `returnToAppRoot()` fecha os modais e limpa as pilhas no caminho de volta até a raiz. Registre `LoginRoute` no `RouterContext` antes de substituir a raiz.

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

### 6. Teste telas com um spy de router

Derive de `Router` e sobrescreva apenas as operações que o teste observa. Depois injete o spy na tela ou chame a ação diretamente.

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

## Plataformas suportadas

- iOS 18.0 ou posterior.
- macOS 14.0 ou posterior.
- Swift 6.2 ou posterior.

O target de testes usa o [ViewInspector](https://github.com/nalexn/ViewInspector) `0.10.3`; apps vinculam apenas `EasyRouter`.

## Autor

Criado e mantido por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes).
