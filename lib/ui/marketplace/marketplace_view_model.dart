import '../../core/view_model.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';

class MarketplaceViewModel extends BaseViewModel {
  MarketplaceViewModel(this._repo);

  final ResidueRepository _repo;

  List<Residue> residues = [];
  String search = '';
  String? material;

  Future<void> load() async {
    final result = await guard(
        () => _repo.marketplace(ResidueFilter(search: search, materialType: material)));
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
