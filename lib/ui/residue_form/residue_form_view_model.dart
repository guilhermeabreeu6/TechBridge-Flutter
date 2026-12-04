import '../../core/impact_calculator.dart';
import '../../core/view_model.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';

class ResidueFormViewModel extends BaseViewModel {
  ResidueFormViewModel(this._repo, {this.editing, String? defaultCity, String? defaultState})
      : material = editing?.materialType ?? 'steel',
        unit = editing?.unit ?? 'kg',
        city = editing?.city ?? defaultCity ?? '',
        state = editing?.state ?? defaultState ?? '';

  final ResidueRepository _repo;
  final Residue? editing;

  String material;
  String unit;
  double quantity = 0;
  final String city;
  final String state;

  bool get isEditing => editing != null;

  /// Prévia do CO₂ evitado, atualizada enquanto o usuário digita.
  double get co2Preview => quantity <= 0 ? 0 : ImpactCalculator.co2SavedKg(material, quantity, unit);

  void setMaterial(String v) {
    material = v;
    notify();
  }

  void setUnit(String v) {
    unit = v;
    notify();
  }

  void setQuantity(String raw) {
    quantity = double.tryParse(raw.replaceAll(',', '.')) ?? 0;
    notify();
  }

  Future<bool> save(ResidueInput input) async {
    final result = await guard(
        () => isEditing ? _repo.update(editing!.id, input) : _repo.create(input));
    return result != null;
  }
}
