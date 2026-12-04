import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/impact_repository.dart';
import 'data/repositories/interest_repository.dart';
import 'data/repositories/residue_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/mock/mock_api_client.dart';
import 'data/services/session_store.dart';
import 'ui/auth/login_screen.dart';
import 'ui/home/home_shell.dart';

/// Raiz do app: injeção de dependências (provider) + tema do Design System.
class TechBridgeApp extends StatelessWidget {
  const TechBridgeApp({super.key, this.api});

  /// Permite injetar outro ApiClient (ex.: HTTP real ou mock sem latência nos testes).
  final ApiClient? api;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionStore()),
        Provider<ApiClient>(create: (_) => api ?? MockApiClient()),
        Provider(create: (c) => AuthRepository(c.read<ApiClient>(), c.read<SessionStore>())),
        Provider(create: (c) => ResidueRepository(c.read<ApiClient>())),
        Provider(create: (c) => InterestRepository(c.read<ApiClient>())),
        Provider(create: (c) => TransactionRepository(c.read<ApiClient>())),
        Provider(create: (c) => ImpactRepository(c.read<ApiClient>())),
      ],
      child: MaterialApp(
        title: 'TechBridge',
        debugShowCheckedModeBanner: false,
        theme: TBTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AuthGate(),
      ),
    );
  }
}

/// Decide entre Login e Home conforme a sessão.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authenticated = context.select<SessionStore, bool>((s) => s.isAuthenticated);
    return authenticated ? const HomeShell() : const LoginScreen();
  }
}
