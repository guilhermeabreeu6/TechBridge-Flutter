import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../data/repositories/impact_repository.dart';
import '../../data/services/session_store.dart';
import '../reports/pnrs_report_screen.dart';
import '../transactions/transactions_screen.dart';
import 'dashboard_view_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Troca a aba do shell (1 = marketplace, 2 = resíduos, 3 = negociações).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => DashboardViewModel(c.read<ImpactRepository>())..load(),
      child: _DashboardView(onNavigate: onNavigate),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final company = context.watch<SessionStore>().company;
    final s = vm.summary;
    final impact = vm.impact;

    Widget body;
    if (vm.loading && s == null) {
      body = const Padding(padding: EdgeInsets.all(TBSpacing.xxl), child: TBLoading());
    } else if (vm.error != null && s == null) {
      body = TBErrorView(message: vm.error!, onRetry: vm.load);
    } else if (s == null || impact == null) {
      body = const SizedBox.shrink();
    } else {
      body = Padding(
        padding: const EdgeInsets.all(TBSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TBMetricCard(
              label: 'CO₂ evitado com ${impact.completedTransactions} transações concluídas',
              value: Fmt.number(double.parse(impact.estimatedCo2SavedKg.toStringAsFixed(0))),
              unit: 'kg CO₂',
              icon: Icons.eco,
              highlight: true,
            ),
            const SizedBox(height: TBSpacing.lg),
            const TBSectionHeader(overline: 'Seus resíduos', title: 'Visão geral'),
            _grid([
              TBMetricCard(label: 'Disponíveis', value: '${s.availableResidues}', icon: Icons.inventory_2_outlined),
              TBMetricCard(label: 'Reservados', value: '${s.reservedResidues}', icon: Icons.lock_clock_outlined),
              TBMetricCard(label: 'Vendidos', value: '${s.soldResidues}', icon: Icons.sell_outlined),
              TBMetricCard(label: 'Material reaproveitado', value: Fmt.number(impact.totalSoldQuantity), unit: 'kg', icon: Icons.recycling),
            ]),
            const SizedBox(height: TBSpacing.lg),
            const TBSectionHeader(overline: 'Negociações', title: 'Conexões B2B'),
            _grid([
              TBMetricCard(label: 'Interesses pendentes', value: '${s.pendingReceivedInterests}', icon: Icons.notifications_active_outlined),
              TBMetricCard(label: 'Interesses enviados', value: '${s.sentInterests}', icon: Icons.send_outlined),
              TBMetricCard(label: 'Vendas concluídas', value: '${s.completedSales}', icon: Icons.trending_up),
              TBMetricCard(label: 'Compras concluídas', value: '${s.completedPurchases}', icon: Icons.shopping_bag_outlined),
            ]),
            const SizedBox(height: TBSpacing.lg),
            const TBSectionHeader(overline: 'Diferencial tecnológico', title: 'Inteligência de dados'),
            TBFeatureTile(
              title: 'Relatório PNRS',
              subtitle: 'Conformidade com a Política Nacional de Resíduos Sólidos',
              icon: Icons.assignment_outlined,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PnrsReportScreen())),
            ),
            const SizedBox(height: TBSpacing.xs),
            TBFeatureTile(
              title: 'Transações',
              subtitle: 'Rastreabilidade completa de vendas e compras',
              icon: Icons.receipt_long_outlined,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const TransactionsScreen())),
            ),
            const SizedBox(height: TBSpacing.xs),
            TBFeatureTile(
              title: 'Encontrar matéria-prima',
              subtitle: 'Explore resíduos disponíveis no marketplace',
              icon: Icons.storefront_outlined,
              onTap: () => onNavigate(1),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SafeArea(
              bottom: false,
              child: TBHeroHeader(
                overline: 'Tech Bridge · LoopIndustrial',
                title: 'Olá, ${company?.companyName ?? 'empresa'}',
                description: 'Acompanhe o impacto da sua empresa na economia circular.',
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }

  /// Grade de 2 colunas com altura definida pelo conteúdo (sem overflow em telas pequenas).
  Widget _grid(List<Widget> children) => Column(
        children: [
          for (var i = 0; i < children.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: TBSpacing.xs),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: children[i]),
                    const SizedBox(width: TBSpacing.xs),
                    Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
                  ],
                ),
              ),
            ),
        ],
      );
}
