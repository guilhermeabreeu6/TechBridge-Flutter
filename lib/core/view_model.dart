import 'package:flutter/foundation.dart';

import 'labels.dart';

/// Base dos ViewModels (MVVM): estado de carregamento/erro e notificação segura.
abstract class BaseViewModel extends ChangeNotifier {
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  bool get loading => _loading;
  String? get error => _error;

  @protected
  void setLoading(bool value) {
    _loading = value;
    notify();
  }

  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  /// Executa [action] controlando loading/erro. Retorna null em caso de falha.
  @protected
  Future<T?> guard<T>(Future<T> Function() action) async {
    _error = null;
    setLoading(true);
    try {
      return await action();
    } catch (e) {
      _error = Labels.error(e);
      return null;
    } finally {
      setLoading(false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
