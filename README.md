# TechBridge · LoopIndustrial

**Conectando resíduos a oportunidades.** Marketplace B2B de economia circular, em Flutter, que
conecta empresas que descartam subprodutos industriais a empresas que podem reaproveitá-los como
matéria-prima, com cálculo de CO₂ evitado, relatório PNRS e estimativa logística.

> Versão Flutter do [LoopIndustrial](https://github.com/guilhermeabreeu6/LoopIndustrial) (FastAPI + HTML).

## Entregas

| Requisito | Onde |
|---|---|
| Tema do app | `packages/techbridge_ds/lib/src/tokens` + `theme` (cores e fontes do pitch) |
| Protótipo das telas | `docs/squad/mvp-loopindustrial/03-designer.md` |
| Design system (componentes) | `packages/techbridge_ds` |
| Sample app do design system | `packages/techbridge_ds/example` |
| Documentação da API (requests/responses) | `docs/api.md` |
| Mock do backend | `lib/data/services/mock/` |
| Telas em MVVM | `lib/ui/<feature>/*_screen.dart` + `*_view_model.dart` |
| Artefatos do squad (PM → PO → Designer → Tech Lead → QA → Revisão) | `docs/squad/mvp-loopindustrial/` |

## Como rodar

```bash
flutter pub get
flutter run                 # escolha Chrome/Edge, Windows ou um emulador Android
```
Conta demo (já preenchida no login): **demo@techbridge.com** / **123456**.
Outras contas do mock (mesma senha): `compras@beta.com`, `contato@gama.com`, `vendas@delta.com`, `eco@epsilon.com`.

Sample app do design system:
```bash
cd packages/techbridge_ds/example && flutter run
```

Testes e análise:
```bash
flutter analyze && flutter test
cd packages/techbridge_ds && flutter test
```

## Arquitetura (MVVM)

```
View (Widget) ─observa─▶ ViewModel (ChangeNotifier) ─usa─▶ Repository ─▶ ApiClient
                                                                         ├─ MockApiClient (ativo)
                                                                         └─ HTTP real (futuro)
```
- **Model** — `lib/data/models`: imutáveis, `fromJson`/`toJson` no formato de `docs/api.md`.
- **View** — `lib/ui/**/_screen.dart`: só renderiza estado e repassa eventos.
- **ViewModel** — `lib/ui/**/_view_model.dart`: estado (`loading`, `error`, dados) e comandos; base em `lib/core/view_model.dart`.
- **Repository** — `lib/data/repositories`: API de domínio, converte JSON ⇄ Model.
- **DI** — `provider`, montado em `lib/app.dart`. Para usar um backend real, implemente `ApiClient`
  com HTTP e passe em `TechBridgeApp(api: ...)`.

## Funcionalidades
- Cadastro e login de empresas
- Marketplace com busca e filtro por material
- Detalhe técnico do resíduo, com CO₂ evitável e estimativa de frete (distância, veículo, custo e emissão)
- Meus resíduos: cadastrar, editar, inativar/reativar e excluir, com prévia de CO₂
- Negociações: interesses recebidos (aceitar/recusar/concluir) e enviados (cancelar)
- Transações (vendas e compras) com rastreabilidade
- Dashboard de impacto e relatório PNRS (Lei 12.305/2010)

## Design system
Paleta do pitch: ardósia `#44546A`, lavanda `#E1E1EB`, grafite `#111116` e verde eco `#4F8A68`.
Tipografia: Playfair Display (títulos) + Open Sans (texto), embarcadas no pacote (licença OFL).
Componentes: `TBButton`, `TBTextField`, `TBCard`, `TBStatusChip`, `TBMetricCard`, `TBHeroHeader`,
`TBSectionHeader`, `TBFeatureTile`, `TBEmptyState`, `TBErrorView`, `TBLoading`.
