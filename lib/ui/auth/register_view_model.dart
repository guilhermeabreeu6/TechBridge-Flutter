import '../../core/view_model.dart';
import '../../data/models/company.dart';
import '../../data/repositories/auth_repository.dart';

class RegisterViewModel extends BaseViewModel {
  RegisterViewModel(this._auth);

  final AuthRepository _auth;

  Future<bool> register(RegisterRequest request) async =>
      await guard(() => _auth.register(request)) != null;
}
