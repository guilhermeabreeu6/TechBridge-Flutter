import '../../core/view_model.dart';
import '../../data/models/impact.dart';
import '../../data/repositories/impact_repository.dart';

class PnrsReportViewModel extends BaseViewModel {
  PnrsReportViewModel(this._repo);

  final ImpactRepository _repo;

  PnrsReport? report;

  Future<void> load() async {
    final r = await guard(_repo.pnrsReport);
    if (r != null) {
      report = r;
      notify();
    }
  }
}
