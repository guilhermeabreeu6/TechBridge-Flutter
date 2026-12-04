import '../../core/view_model.dart';
import '../../data/repositories/auth_repository.dart';

class LoginViewModel extends BaseViewModel {
  LoginViewModel(this._auth);

  final AuthRepository _auth;

  /// Conta demo do mock (ver MockDatabase).
  static const demoEmail = 'demo@techbridge.com';
  static const demoPassword = '123456';

  Future<bool> login(String email, String password) async =>
      await guard(() => _auth.login(email, password)) != null;
}
