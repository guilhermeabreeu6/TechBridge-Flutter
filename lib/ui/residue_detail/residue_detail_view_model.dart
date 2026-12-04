import '../../core/impact_calculator.dart';
import '../../core/labels.dart';
import '../../core/view_model.dart';
import '../../data/models/impact.dart';
import '../../data/models/interest.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/interest_repository.dart';
import '../../data/repositories/residue_repository.dart';

class ResidueDetailViewModel extends BaseViewModel {
  ResidueDetailViewModel(this._residues, this._interests, this.residueId, this.currentCompanyId);

  final ResidueRepository _residues;
  final InterestRepository _interests;
  final int residueId;
  final int currentCompanyId;

  Residue? residue;
  LogisticsEstimate? logistics;
  bool interestSent = false;
  bool sending = false;
  String? actionError;

  bool get isOwner => residue?.companyId == currentCompanyId;
  bool get canShowInterest =>
      residue != null && !isOwner && residue!.status == ResidueStatus.available && !interestSent;

  double get co2SavedKg => residue == null
      ? 0
      : ImpactCalculator.co2SavedKg(residue!.materialType, residue!.quantity, residue!.unit);

  Future<void> load() async {
    await guard(() async {
      residue = await _residues.byId(residueId);
      if (isOwner) {
        logistics = null;
        interestSent = false;
      } else {
        final r = await Future.wait([_residues.logistics(residueId), _interests.sent()]);
        logistics = r[0] as LogisticsEstimate;
        // Persiste o aviso: já existe interesse ativo desta empresa para o resíduo?
        interestSent = (r[1] as List<Interest>).any((i) =>
            i.residueId == residueId &&
            (i.status == InterestStatus.pending || i.status == InterestStatus.accepted));
      }
    });
  }

  Future<bool> sendInterest(String? message) async {
    sending = true;
    actionError = null;
    notify();
    try {
      await _interests.create(residueId, message);
      interestSent = true;
      return true;
    } catch (e) {
      actionError = Labels.error(e);
      return false;
    } finally {
      sending = false;
      notify();
    }
  }
}
