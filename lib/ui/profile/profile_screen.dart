import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/session_store.dart';
import '../reports/pnrs_report_screen.dart';
import '../transactions/transactions_screen.dart';
import 'profile_view_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => ProfileViewModel(c.read<SessionStore>(), c.read<AuthRepository>()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final company = vm.company;
    if (company == null) return const SizedBox.shrink();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SafeArea(
            bottom: false,
            child: TBHeroHeader(
              overline: company.industry,
              title: company.companyName,
              description: company.email,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(TBSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TBCard(
                  tone: TBCardTone.mist,
                  child: Column(children: [
                    _info(Icons.place_outlined, 'Localização', company.location),
                    _info(Icons.factory_outlined, 'Setor', company.industry),
                    if (company.createdAt != null)
                      _info(Icons.calendar_today_outlined, 'Membro desde', Fmt.date(company.createdAt!)),
                  ]),
                ),
                const SizedBox(height: TBSpacing.lg),
                TBFeatureTile(
                  title: 'Minhas transações',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const TransactionsScreen())),
                ),
                const SizedBox(height: TBSpacing.xs),
                TBFeatureTile(
                  title: 'Relatório PNRS',
                  icon: Icons.assignment_outlined,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const PnrsReportScreen())),
                ),
                const SizedBox(height: TBSpacing.lg),
                TBButton(
                  label: 'Sair',
                  icon: Icons.logout,
                  variant: TBButtonVariant.secondary,
                  onPressed: vm.logout,
                ),
                const SizedBox(height: TBSpacing.md),
                Text('TechBridge · LoopIndustrial v0.1.0 (backend mock)',
                    style: TBTypography.caption, textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: TBColors.slate),
        title: Text(label, style: TBTypography.caption),
        subtitle: Text(value, style: TBTypography.bodyText),
      );
}
