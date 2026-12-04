import 'package:flutter_test/flutter_test.dart';
import 'package:techbridge/core/impact_calculator.dart';

void main() {
  test('usa o fator do material e arredonda em 2 casas', () {
    expect(ImpactCalculator.co2SavedKg('steel', 1200, 'kg'), 2280.0);
    expect(ImpactCalculator.co2SavedKg('aluminum', 1.5, 'kg'), 13.5);
  });

  test('converte toneladas para kg', () {
    expect(ImpactCalculator.co2SavedKg('glass', 3, 't'), 1800.0);
  });

  test('material desconhecido usa fator 1.0', () {
    expect(ImpactCalculator.co2SavedKg('other', 10, 'kg'), 10.0);
  });
}
