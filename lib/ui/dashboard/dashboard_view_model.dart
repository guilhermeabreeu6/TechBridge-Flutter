import '../../core/view_model.dart';
import '../../data/models/dashboard.dart';
import '../../data/models/impact.dart';
import '../../data/repositories/impact_repository.dart';

class DashboardViewModel extends BaseViewModel {
  DashboardViewModel(this._repo);

  final ImpactRepository _repo;

  DashboardSummary? summary;
  ImpactSummary? impact;

  Future<void> load() async {
    await guard(() async {
      final results = await Future.wait([_repo.dashboard(), _repo.summary()]);
      summary = results[0] as DashboardSummary;
      impact = results[1] as ImpactSummary;
    });
  }
}
