/// Contrato de transporte com o backend (ver docs/api.md).
///
/// Retorna o JSON decodificado (Map/List/null) ou lança [ApiException].
/// Implementações: `MockApiClient` (ativa) e, no futuro, um cliente HTTP real.
abstract interface class ApiClient {
  /// Token Bearer usado nas rotas autenticadas.
  set token(String? value);

  Future<dynamic> get(String path, {Map<String, String>? query});
  Future<dynamic> post(String path, {Object? body});
  Future<dynamic> put(String path, {Object? body});
  Future<dynamic> patch(String path, {Object? body});
  Future<dynamic> delete(String path);
}
