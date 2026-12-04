abstract final class Validators {
  static String? required(String? v, [String field = 'Campo']) =>
      (v == null || v.trim().isEmpty) ? '$field obrigatório' : null;

  static String? minLength(String? v, int min, [String field = 'Campo']) =>
      required(v, field) ?? (v!.trim().length < min ? 'Mínimo de $min caracteres' : null);

  static String? email(String? v) {
    final r = required(v, 'E-mail');
    if (r != null) return r;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim()) ? null : 'E-mail inválido';
  }

  static String? password(String? v) => minLength(v, 6, 'Senha');

  static String? uf(String? v) {
    final r = required(v, 'UF');
    if (r != null) return r;
    return RegExp(r'^[A-Za-z]{2}$').hasMatch(v!.trim()) ? null : 'Use a sigla (ex.: MG)';
  }

  static String? positiveNumber(String? v) {
    final r = required(v, 'Quantidade');
    if (r != null) return r;
    final n = double.tryParse(v!.replaceAll(',', '.'));
    return (n == null || n <= 0) ? 'Informe um número maior que zero' : null;
  }
}
