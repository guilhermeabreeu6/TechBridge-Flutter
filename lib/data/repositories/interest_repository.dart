import '../models/interest.dart';
import '../services/api_client.dart';

class InterestRepository {
  InterestRepository(this._api);

  final ApiClient _api;

  List<Interest> _list(dynamic json) =>
      (json as List).map((e) => Interest.fromJson(e as Map<String, dynamic>)).toList();

  Future<Interest> create(int residueId, String? message) async => Interest.fromJson(
      await _api.post('/interests/residues/$residueId',
          body: {'message': (message?.trim().isEmpty ?? true) ? null : message!.trim()})
          as Map<String, dynamic>);

  Future<List<Interest>> sent() async => _list(await _api.get('/interests/sent'));
  Future<List<Interest>> received() async => _list(await _api.get('/interests/received'));

  Future<Interest> setStatus(int id, InterestStatus status) async => Interest.fromJson(
      await _api.patch('/interests/$id/status', body: {'status': status.name}) as Map<String, dynamic>);

  Future<Interest> complete(int id, String? notes) async => Interest.fromJson(
      await _api.patch('/interests/$id/complete', body: {'final_notes': notes}) as Map<String, dynamic>);
}
