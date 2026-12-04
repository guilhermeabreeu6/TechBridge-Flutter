import '../models/impact.dart';
import '../models/residue.dart';
import '../services/api_client.dart';

class ResidueRepository {
  ResidueRepository(this._api);

  final ApiClient _api;

  List<Residue> _list(dynamic json) =>
      (json as List).map((e) => Residue.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<Residue>> marketplace([ResidueFilter filter = const ResidueFilter()]) async =>
      _list(await _api.get('/residues', query: filter.toQuery()));

  Future<List<Residue>> myResidues() async => _list(await _api.get('/residues/my-residues'));

  Future<Residue> byId(int id) async =>
      Residue.fromJson(await _api.get('/residues/$id') as Map<String, dynamic>);

  Future<Residue> create(ResidueInput input) async =>
      Residue.fromJson(await _api.post('/residues', body: input.toJson()) as Map<String, dynamic>);

  Future<Residue> update(int id, ResidueInput input) async =>
      Residue.fromJson(await _api.put('/residues/$id', body: input.toJson()) as Map<String, dynamic>);

  Future<Residue> setStatus(int id, ResidueStatus status) async => Residue.fromJson(
      await _api.patch('/residues/$id/status', body: {'status': status.name}) as Map<String, dynamic>);

  Future<void> delete(int id) => _api.delete('/residues/$id');

  Future<LogisticsEstimate> logistics(int residueId) async => LogisticsEstimate.fromJson(
      await _api.get('/logistics/estimate/$residueId') as Map<String, dynamic>);
}
