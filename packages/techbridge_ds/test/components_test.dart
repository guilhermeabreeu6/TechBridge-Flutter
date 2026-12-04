import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

Widget _wrap(Widget child) =>
    MaterialApp(theme: TBTheme.light(), home: Scaffold(body: child));

void main() {
  testWidgets('TBButton dispara onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(TBButton(label: 'Entrar', onPressed: () => taps++)));
    await tester.tap(find.text('Entrar'));
    expect(taps, 1);
  });

  testWidgets('TBButton em loading mostra spinner e não dispara', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(TBButton(label: 'Entrar', loading: true, onPressed: () => taps++)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(TBButton));
    expect(taps, 0);
  });

  testWidgets('TBMetricCard mostra valor e unidade', (tester) async {
    await tester.pumpWidget(_wrap(const TBMetricCard(label: 'CO₂', value: '10', unit: 'kg')));
    expect(find.textContaining('10'), findsOneWidget);
    expect(find.text('CO₂'), findsOneWidget);
  });

  testWidgets('TBStatusChip e TBEmptyState renderizam', (tester) async {
    await tester.pumpWidget(_wrap(const Column(children: [
      TBStatusChip(label: 'Disponível', tone: TBStatusTone.success),
      Expanded(child: TBEmptyState(title: 'Vazio')),
    ])));
    expect(find.text('Disponível'), findsOneWidget);
    expect(find.text('Vazio'), findsOneWidget);
  });
}
