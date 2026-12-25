# Glossário

## Deeplink

URL com esquema registrado no app que aponta para o `id` de uma rota registrada e escolhe a operação de navegação pelo parâmetro `presentation_style`.

- **Exemplo** `myapp://DetailRoute-123?presentation_style=sheet` abre `DetailRoute(itemId: "123")` como sheet.
- **Diferença em relação a conceitos próximos** Um deeplink é a representação em URL de uma navegação; a operação executada é uma rota ou view dinâmica do router.
- **Referências** [Router.swift](../Sources/EasyRouter/Router.swift) e [README](../README.md#4-handle-deeplinks).

## Pilha de navegação

Lista ordenada de destinos empilhados pelo `NavigationStack` do `RouterContext`, exposta em `Router.navigationStackDestination`.

- **Também chamado de** Stack de navegação.
- **Exemplo** `router.push(to:)` acrescenta um destino ao fim da pilha; `router.pop()` remove o último.
- **Diferença em relação a conceitos próximos** Não inclui modais: sheets e full screen covers ficam em propriedades próprias do `Router`.
- **Referências** [Router.swift](../Sources/EasyRouter/Router.swift) e [RouterContext.swift](../Sources/EasyRouter/RouterContext.swift).

## Presentation style

Valor do parâmetro de consulta `presentation_style` que mapeia um deeplink para uma operação do router.

- **Exemplo** `push`, `sheet`, `full_screen`, `replace`, `replace_root` e `replace_app_root`; ausente ou desconhecido usa `push`.
- **Referências** [Router.swift](../Sources/EasyRouter/Router.swift) e [README](../README.md#4-handle-deeplinks).

## Raiz

Destino exibido no lugar do `rootBuilder` do `RouterContext`, identificado por `Router.rootRouteId` e, no `replaceRoot` tipado, pela instância em `Router.rootRoute`. Pode ser alterado em `replaceRoot(with:)` ou `replaceAppRoot(with:)`.

- **Também chamado de** Root route, root do contexto, app root.
- **Exemplo** Após logout, `router.replaceAppRoot(with: LoginRoute())` troca a raiz do router raiz da hierarquia sem precisar registrar a rota.
- **Diferença em relação a conceitos próximos** A raiz é um destino; com o overload tipado ela não precisa estar registrada. A pilha de navegação começa vazia e exibe a raiz até que haja pushes.
- **Referências** [RouterContext.swift](../Sources/EasyRouter/RouterContext.swift) e [Router.swift](../Sources/EasyRouter/Router.swift).

## Rota

Tipo que conforma ao protocolo `Route` e descreve o conteúdo de um destino por meio de `content(router:)` e de um `id` estável (o nome do tipo por padrão).

- **Exemplo** `struct ProfileRoute: Route { func content(router: Router) -> AnyView { AnyView(Text("Profile")) } }`.
- **Diferença em relação a conceitos próximos** Uma rota pode ser passada diretamente aos métodos tipados (`router.push(ProfileRoute(userId: "123"))`) sem registro; o registro no `RouterContext` é necessário para navegação por `id` e deeplinks. Uma view dinâmica é criada no ponto de chamada e não precisa ser declarada antes.
- **Referências** [Route.swift](../Sources/EasyRouter/Route.swift) e [README](../README.md#1-define-routes-and-navigate).

## Rota dinâmica

Destino criado inline por uma closure `(Router) -> Content` nas sobrecargas de `push`, `present`, `presentFullScreen`, `replace`, `replaceRoot` e `replaceAppRoot`, com `id` opcional.

- **Exemplo** `router.push(id: "item-detail") { Text("Item detail") }`.
- **Diferença em relação a conceitos próximos** Quando o `id` é explícito, a rota dinâmica é registrada ou substitui o registro existente com o mesmo `id`; quando o `id` é automático (UUID), ela não é adicionada a `registeredRoutes`.
- **Referências** [Router.swift](../Sources/EasyRouter/Router.swift).

## Router

Classe observável (`@Observable`, `@MainActor`, `open`) que mantém a pilha, os modais, a raiz e o tratamento de deeplinks, além de expor as operações de navegação sobrescrevíveis.

- **Exemplo** `@Environment(Router.self) private var router` seguido de `router.push(ProfileRoute(userId: "123"))` ou `router.push(to: ProfileRoute(userId: "123").id)`.
- **Referências** [Router.swift](../Sources/EasyRouter/Router.swift) e [README](../README.md#overview).

## RouterContext

View que cria o `Router`, injeta-o no environment e hospeda o `NavigationStack`, o sheet e o full screen cover. Também registra rotas com `.routerRegisterRoute(_:)`.

- **Exemplo** `RouterContext { _ in HomeView() }.routerRegisterRoute(ProfileRoute())`.
- **Diferença em relação a conceitos próximos** O `RouterContext` é a view de entrada; o `Router` é o objeto de navegação que as telas consultam.
- **Referências** [RouterContext.swift](../Sources/EasyRouter/RouterContext.swift).

## RouterDestination

Estrutura que envolve uma rota (`any Route`) para uso na pilha e nos modais, com igualdade e hash baseados no `id` da rota.

- **Exemplo** `router.navigationStackDestination.map(\.id)` devolve os ids dos destinos empilhados.
- **Referências** [RouterDestination.swift](../Sources/EasyRouter/RouterDestination.swift).
