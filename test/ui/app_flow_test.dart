import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:techbridge/app.dart';
import 'package:techbridge/data/services/mock/mock_api_client.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('login com conta demo abre o dashboard e navega pelas abas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(TechBridgeApp(api: MockApiClient(latency: Duration.zero)));
    expect(find.text('Entrar'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, 'Entrar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Olá, TechBridge Demo'), findsOneWidget);
    expect(find.textContaining('CO₂ evitado'), findsOneWidget);

    await tester.tap(find.text('Marketplace').last);
    await tester.pumpAndSettle();
    expect(find.text('Caco de vidro incolor'), findsOneWidget);

    await tester.tap(find.text('Caco de vidro incolor'));
    await tester.pumpAndSettle();
    expect(find.text('Ficha do material'), findsOneWidget);
    expect(find.text('Tenho interesse'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Negociações').last);
    await tester.pumpAndSettle();
    expect(find.text('Recebidos (2)'), findsOneWidget);

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair'));
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Criar conta da empresa'), findsOneWidget);
  });
}
