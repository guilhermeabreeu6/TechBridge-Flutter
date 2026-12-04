# 06 · Fechamento — correções pós-revisão e status

## Achados da revisão (05-revisao.md) tratados
| # | Achado | Status |
|---|---|---|
| I1 | "Aceitar" exibido para interesse cujo resíduo já foi reservado | Corrigido: só aparece com resíduo `available` |
| I2 | `TextEditingController` descartado antes do fim da animação do sheet/dialog | Corrigido: `_InterestSheet` e `_CompleteDialog` são donos do controller |
| I3 | Mock aceitava transições a partir de status não-pendente | Corrigido: só a partir de `pending`; docs/api.md atualizado |
| M1 | Dono podia forçar `sold`/`reserved` via PATCH/PUT | Corrigido no mock + docs |
| M2 | Mensagens de erro em inglês | Corrigido: traduções em `core/labels.dart` |
| M3 | Aviso de interesse enviado não persistia ao reabrir | Corrigido: detalhe consulta `/interests/sent` (pendente/aceito) |
| M4 | Falha ao recarregar após ação exibida como sucesso | Corrigido: mensagem avisa que a ação foi feita mas a lista não atualizou |
| M5 | Perfil sem ViewModel | Corrigido: `ProfileViewModel` |
| M6 | Buscas do marketplace podiam chegar fora de ordem | Corrigido: só a resposta da busca mais recente é aplicada |

## Testes
- App: 29 testes (mock/regras de negócio, cálculo de CO₂, ViewModels, fluxo de widget) — todos passando.
- Design system: 4 testes de widget — todos passando.
- `flutter analyze`: sem issues. `flutter build web --release`: OK.

## Release notes v0.1.0
- Design system `techbridge_ds` (tema do pitch, 11 componentes, sample app).
- App LoopIndustrial: auth, marketplace, detalhe com CO₂ e frete, CRUD de resíduos,
  negociações, transações, dashboard de impacto e relatório PNRS.
- Backend mock com o contrato de `docs/api.md`.
