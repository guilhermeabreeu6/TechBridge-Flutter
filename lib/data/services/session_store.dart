import 'package:flutter/foundation.dart';

import '../models/company.dart';

/// Sessão em memória: token + empresa logada. Notifica o AuthGate.
class SessionStore extends ChangeNotifier {
  String? _token;
  Company? _company;

  String? get token => _token;
  Company? get company => _company;
  bool get isAuthenticated => _token != null && _company != null;

  void start(String token, Company company) {
    _token = token;
    _company = company;
    notifyListeners();
  }

  void clear() {
    _token = null;
    _company = null;
    notifyListeners();
  }
}
