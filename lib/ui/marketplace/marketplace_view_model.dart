import '../../core/view_model.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';

class MarketplaceViewModel extends BaseViewModel {
  MarketplaceViewModel(this._repo);

  final ResidueRepository _repo;

  List<Residue> residues = [];
  String search = '';
  String? material;

  /// Incrementado a cada busca; respostas de buscas antigas são descartadas.
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    final result = await guard(
        () => _repo.marketplace(ResidueFilter(search: search, materialType: material)));
    if (id != _requestId) return;
    if (result != null) {
      residues = result;
      notify();
    }
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setMaterial(String? value) {
    material = value;
    load();
  }
}
