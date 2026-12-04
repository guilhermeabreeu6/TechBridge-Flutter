import '../../core/view_model.dart';
import '../../data/models/company.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/session_store.dart';

/// Perfil: expõe a empresa da sessão e a ação de sair.
class ProfileViewModel extends BaseViewModel {
  ProfileViewModel(this._session, this._auth) {
    _session.addListener(notify);
  }

  final SessionStore _session;
  final AuthRepository _auth;

  Company? get company => _session.company;

  void logout() => _auth.logout();

  @override
  void dispose() {
    _session.removeListener(notify);
    super.dispose();
  }
}
