import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/labels.dart';
import '../../data/repositories/impact_repository.dart';
import 'pnrs_report_view_model.dart';

class PnrsReportScreen extends StatelessWidget {
  const PnrsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => PnrsReportViewModel(c.read<ImpactRepository>())..load(),
      child: const _ReportView(),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PnrsReportViewModel>();
    final r = vm.report;
    return Scaffold(
      appBar: AppBar(title: const Text('Relatório PNRS')),
      body: () {
        if (vm.loading && r == null) return const TBLoading();
        if (vm.error != null || r == null) {
          return TBErrorView(message: vm.error ?? 'Relatório indisponível.', onRetry: vm.load);
        }
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            TBHeroHeader(
              overline: 'Conformidade legal · Lei 12.305/2010',
              title: 'Logística reversa ${r.period}',
              description: '${r.companyName} · gerado em ${Fmt.date(r.generatedAt)}',
            ),
            Padding(
              padding: const EdgeInsets.all(TBSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                      child: TBMetricCard(
                          label: 'Resíduos desviados de aterro',
                          value: Fmt.number(r.totalDivertedKg),
                          unit: 'kg',
                          icon: Icons.recycling),
                    ),
                    const SizedBox(width: TBSpacing.xs),
                    Expanded(
                      child: TBMetricCard(
                          label: 'CO₂ evitado',
                          value: Fmt.number(double.parse(r.co2SavedKg.toStringAsFixed(0))),
                          unit: 'kg',
                          icon: Icons.eco,
                          highlight: true),
                    ),
                  ]),
                  const SizedBox(height: TBSpacing.lg),
                  const TBSectionHeader(overline: 'Destinação', title: 'Movimentações comprovadas'),
                  if (r.items.isEmpty)
                    const TBEmptyState(
                        icon: Icons.assignment_outlined,
                        title: 'Sem movimentações',
                        message: 'Conclua vendas no marketplace para compor o relatório.')
                  else
                    TBCard(
                      tone: TBCardTone.mist,
                      child: Column(
                        children: [
                          for (final item in r.items)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.verified_outlined, color: TBColors.eco),
                              title: Text('${Labels.material(item.materialType)} · ${Fmt.kg(item.quantityKg)}',
                                  style: TBTypography.subtitle.copyWith(fontSize: 14)),
                              subtitle: Text(
                                  'Destino: ${item.destinationCompany} · ${Fmt.date(item.completedAt)} · TX #${item.transactionId}',
                                  style: TBTypography.caption),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: TBSpacing.md),
                  Text(
                    'Documento de apoio à comprovação de destinação ambientalmente adequada. '
                    'Valores de CO₂ são estimativas baseadas em fatores médios por material.',
                    style: TBTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        );
      }(),
    );
  }
}
