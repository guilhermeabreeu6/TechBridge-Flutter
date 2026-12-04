# TechBridge / LoopIndustrial

## Stack
- Flutter 3.44 / Dart 3.12 · provider · intl
- Design system local: `packages/techbridge_ds`
- Backend: mock em memória (`lib/data/services/mock`) seguindo `docs/api.md`

## Comandos
- instalar: `flutter pub get`
- teste: `flutter test` (e `cd packages/techbridge_ds && flutter test`)
- lint: `flutter analyze`
- build: `flutter build web` | `flutter build apk`

## Convenções
- MVVM: View (`*_screen.dart`) só observa o ViewModel (`*_view_model.dart`, estende `BaseViewModel`).
- ViewModels falam com Repositories; Repositories com `ApiClient`. Nunca chamar `ApiClient` da UI.
- Toda UI usa tokens/componentes do `techbridge_ds`; não usar cores literais nas telas.
- Mudou o contrato da API? Atualize `docs/api.md` e o mock juntos.
- Textos da interface em pt-BR; erros da API traduzidos em `core/labels.dart`.

## Squad Bot
Fluxo: pm -> po -> designer -> tech-lead -> dev -> qa -> tech-lead (revisão) -> devops.
Artefatos em `docs/squad/<slug>/`.
