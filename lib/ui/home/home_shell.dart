import 'package:flutter/material.dart';

import '../dashboard/dashboard_screen.dart';
import '../interests/interests_screen.dart';
import '../marketplace/marketplace_screen.dart';
import '../my_residues/my_residues_screen.dart';
import '../profile/profile_screen.dart';

/// Shell autenticado com navegação inferior. Cada aba é recriada ao ser
/// selecionada, garantindo dados atualizados após ações em outras abas.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onNavigate: _go),
      const MarketplaceScreen(),
      const MyResiduesScreen(),
      const InterestsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Marketplace'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Resíduos'),
          NavigationDestination(icon: Icon(Icons.handshake_outlined), selectedIcon: Icon(Icons.handshake), label: 'Negociações'),
          NavigationDestination(icon: Icon(Icons.business_outlined), selectedIcon: Icon(Icons.business), label: 'Perfil'),
        ],
      ),
    );
  }
}
