# 04 · Tech Lead — Plano técnico (MVVM)

## Arquitetura
```
View (Widget)  ──observa──▶  ViewModel (ChangeNotifier)  ──usa──▶  Repository  ──▶  ApiClient
   ui/<feature>/*_screen.dart      ui/<feature>/*_view_model.dart   data/repositories   data/services
                                                                                        ├─ mock/ (ativo)
                                                                                        └─ http (futuro)
```
- **Model:** `lib/data/models` — classes imutáveis com `fromJson`/`toJson` no formato de `docs/api.md`.
- **View:** só renderiza estado e repassa eventos; zero regra de negócio.
- **ViewModel:** `ChangeNotifier` com estado (`loading`, `error`, dados) e comandos (`load()`, `submit()`).
- **Repository:** API de domínio para os ViewModels; converte JSON ⇄ Model.
- **ApiClient:** interface `get/post/put/patch/delete` retornando JSON (`dynamic`) ou lançando `ApiException(status, detail)`.
  O `MockApiClient` roteia caminho+método para handlers em memória, com latência simulada e as
  mesmas regras do backend de referência. Trocar por HTTP = nova implementação de `ApiClient`.
- **DI:** `provider` (`MultiProvider` no `main.dart`). Sessão (`SessionStore`) guarda token e empresa.
- **Navegação:** `Navigator` + rotas nomeadas simples; `AuthGate` decide Login × Shell.

## Pastas
```
lib/
  main.dart · app.dart
  core/            (formatters, labels pt-BR, mapeamento de status, validators)
  data/models/     company, residue, interest, transaction, dashboard, impact, logistics, pnrs_report
  data/services/   api_client.dart, api_exception.dart, session_store.dart, mock/
  data/repositories/ auth, residue, interest, transaction, impact
  ui/auth/ ui/home/ ui/dashboard/ ui/marketplace/ ui/residue_detail/
  ui/my_residues/ ui/residue_form/ ui/interests/ ui/transactions/ ui/reports/ ui/profile/
```

## Testes
- Unitários: mock API (regras de negócio), cálculo de CO₂, ViewModels principais.
- Widget: login com conta demo leva à shell.

## Dependências
`provider`, `intl`, `techbridge_ds` (path).
