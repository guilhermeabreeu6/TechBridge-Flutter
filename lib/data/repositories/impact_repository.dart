import '../models/dashboard.dart';
import '../models/impact.dart';
import '../services/api_client.dart';

class ImpactRepository {
  ImpactRepository(this._api);

  final ApiClient _api;

  Future<DashboardSummary> dashboard() async =>
      DashboardSummary.fromJson(await _api.get('/dashboard/summary') as Map<String, dynamic>);

  Future<ImpactSummary> summary() async =>
      ImpactSummary.fromJson(await _api.get('/impact/summary') as Map<String, dynamic>);

  Future<ImpactEstimate> estimate(String material, double quantity, String unit) async =>
      ImpactEstimate.fromJson(await _api.get('/impact/estimate', query: {
        'material_type': material,
        'quantity': '$quantity',
        'unit': unit,
      }) as Map<String, dynamic>);

  Future<PnrsReport> pnrsReport() async =>
      PnrsReport.fromJson(await _api.get('/reports/pnrs') as Map<String, dynamic>);
}
