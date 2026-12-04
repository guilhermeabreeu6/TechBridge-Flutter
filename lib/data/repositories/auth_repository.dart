import '../models/company.dart';
import '../services/api_client.dart';
import '../services/session_store.dart';

class AuthRepository {
  AuthRepository(this._api, this._session);

  final ApiClient _api;
  final SessionStore _session;

  Future<Company> login(String email, String password) async {
    final res = await _api.post('/companies/login',
        body: {'email': email.trim(), 'password': password}) as Map<String, dynamic>;
    final token = res['access_token'] as String;
    _api.token = token;
    final me = Company.fromJson(await _api.get('/companies/me') as Map<String, dynamic>);
    _session.start(token, me);
    return me;
  }

  Future<Company> register(RegisterRequest request) async {
    await _api.post('/companies/register', body: request.toJson());
    return login(request.email, request.password);
  }

  void logout() {
    _api.token = null;
    _session.clear();
  }
}
