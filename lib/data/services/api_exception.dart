/// Erro da API: status HTTP + `detail` (formato `{"detail": "..."}` do backend).
class ApiException implements Exception {
  const ApiException(this.statusCode, this.detail);

  final int statusCode;
  final String detail;

  @override
  String toString() => 'ApiException($statusCode): $detail';
}
