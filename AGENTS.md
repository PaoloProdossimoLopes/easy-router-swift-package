## Sobre

EasyRouter é um pacote SwiftPM de navegação declarativa para SwiftUI. Ele expõe `Router`, `RouterContext` e o protocolo `Route` em um único produto (`EasyRouter`) para que o app consumidor não precise gerenciar `NavigationPath`, sheets e full screen covers manualmente. As regras valem para qualquer alteração no pacote, nos exemplos e nos testes.

## Comandos

- `swift test` — compila o pacote e executa a suíte Swift Testing na raiz do repositório; requer Swift 6.2 ou posterior.
- `actionlint` — valida o workflow em `.github/workflows/build_and_test_packages.yml` na raiz do repositório.

## Pastas

- `Sources/EasyRouter/` — implementação do pacote: `Router`, `RouterContext`, `Route`, `RouterDestination` e a extensão do environment.
- `Tests/EasyRouterTests/` — testes de comportamento do router e dublês em `Doubles/`.
- `Example/` — app de exemplo em Xcode que consome o pacote localmente pela referência `../..`.
- `i18n/` — traduções do README em português do Brasil e espanhol.
- `skills/easy-router-swift-package-guide/` — guia de agente para consumidores do pacote; `.agents/skills/` mantém a cópia usada na descoberta local.
- `.github/workflows/` — workflow que chama a CI compartilhada de pacotes Swift.
- `.context/` — glossário do domínio em `GLOSSARY.md`.
