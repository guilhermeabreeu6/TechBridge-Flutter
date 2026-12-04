import '../../core/labels.dart';
import '../../core/view_model.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';

class MyResiduesViewModel extends BaseViewModel {
  MyResiduesViewModel(this._repo);

  final ResidueRepository _repo;

  List<Residue> residues = [];

  Future<void> load() async {
    final result = await guard(_repo.myResidues);
    if (result != null) {
      residues = result;
      notify();
    }
  }

  /// Alterna entre disponível e inativo. Retorna mensagem de erro ou null.
  Future<String?> toggleActive(Residue r) async {
    try {
      await _repo.setStatus(
          r.id, r.status == ResidueStatus.inactive ? ResidueStatus.available : ResidueStatus.inactive);
      await load();
      return null;
    } catch (e) {
      return Labels.error(e);
    }
  }

  Future<String?> delete(Residue r) async {
    try {
      await _repo.delete(r.id);
      await load();
      return null;
    } catch (e) {
      return Labels.error(e);
    }
  }
}
