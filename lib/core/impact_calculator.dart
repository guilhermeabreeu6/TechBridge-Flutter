/// Regras de cálculo de impacto, compartilhadas pelo mock e pela UI.
/// Fatores (kg CO₂ evitado por kg reaproveitado) herdados do backend LoopIndustrial.
abstract final class ImpactCalculator {
  static const factors = <String, double>{
    'metal': 1.8,
    'steel': 1.9,
    'aluminum': 9.0,
    'copper': 3.5,
    'plastic': 2.5,
    'paper': 1.1,
    'cardboard': 1.0,
    'glass': 0.6,
    'wood': 0.9,
    'textile': 2.0,
    'rubber': 2.8,
  };

  static double factorFor(String material) => factors[material.toLowerCase().trim()] ?? 1.0;

  /// Converte para kg. `t` e `m3` ×1000, `kg`/`L`/`un` ×1 (densidade 1 assumida).
  static double toKg(double quantity, String unit) => switch (unit.toLowerCase()) {
        't' || 'm3' => quantity * 1000,
        _ => quantity,
      };

  static double co2SavedKg(String material, double quantity, String unit) =>
      double.parse((toKg(quantity, unit) * factorFor(material)).toStringAsFixed(2));
}
