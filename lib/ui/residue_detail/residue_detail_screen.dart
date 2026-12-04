import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/labels.dart';
import '../../data/repositories/interest_repository.dart';
import '../../data/repositories/residue_repository.dart';
import '../../data/services/session_store.dart';
import 'residue_detail_view_model.dart';

class ResidueDetailScreen extends StatelessWidget {
  const ResidueDetailScreen({super.key, required this.residueId});

  final int residueId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => ResidueDetailViewModel(
        c.read<ResidueRepository>(),
        c.read<InterestRepository>(),
        residueId,
        c.read<SessionStore>().company!.id,
      )..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  Future<void> _askInterest(BuildContext context) async {
    final vm = context.read<ResidueDetailViewModel>();
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _InterestSheet(),
    );
    if (message == null || !context.mounted) return;
    final ok = await vm.sendInterest(message);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Interesse enviado! Acompanhe em Negociações.' : vm.actionError!),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ResidueDetailViewModel>();
    final r = vm.residue;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do resíduo')),
      body: () {
        if (vm.loading && r == null) return const TBLoading();
        if (vm.error != null || r == null) {
          return TBErrorView(message: vm.error ?? 'Resíduo não encontrado.', onRetry: vm.load);
        }
        final logistics = vm.logistics;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            TBHeroHeader(
              overline: Labels.material(r.materialType),
              title: r.title,
              description: r.description,
              child: TBStatusChip(
                  label: Labels.residueStatus(r.status), tone: Labels.residueTone(r.status)),
            ),
            Padding(
              padding: const EdgeInsets.all(TBSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TBSectionHeader(overline: 'Especificações técnicas', title: 'Ficha do material'),
                  TBCard(
                    tone: TBCardTone.mist,
                    child: Column(children: [
                      _row('Material', Labels.material(r.materialType)),
                      _row('Quantidade', Fmt.quantity(r.quantity, r.unit)),
                      _row('Localização', r.location),
                      if (r.company != null) ...[
                        _row('Empresa', r.company!.companyName),
                        _row('Setor', r.company!.industry),
                      ],
                      if (r.createdAt != null) _row('Publicado em', Fmt.date(r.createdAt!)),
                    ]),
                  ),
                  const SizedBox(height: TBSpacing.lg),
                  const TBSectionHeader(overline: 'Impacto', title: 'Ganho ambiental'),
                  TBMetricCard(
                    label: 'CO₂ que deixa de ser emitido ao reaproveitar este lote',
                    value: Fmt.number(double.parse(vm.co2SavedKg.toStringAsFixed(0))),
                    unit: 'kg CO₂',
                    icon: Icons.eco,
                    highlight: true,
                  ),
                  if (logistics != null) ...[
                    const SizedBox(height: TBSpacing.lg),
                    const TBSectionHeader(overline: 'Logística otimizada', title: 'Estimativa de frete'),
                    TBFeatureTile(
                      icon: Icons.local_shipping_outlined,
                      title: '${Fmt.number(logistics.distanceKm)} km · ${logistics.recommendedVehicle}',
                      subtitle:
                          'Custo estimado ${Fmt.money(logistics.estimatedCostBrl)} · emissão do transporte ${Fmt.kg(logistics.transportCo2Kg)}',
                    ),
                    const SizedBox(height: TBSpacing.xs),
                    Text(
                      'Saldo ambiental: ${Fmt.kg(vm.co2SavedKg - logistics.transportCo2Kg)} de CO₂ evitados já descontando o transporte.',
                      style: TBTypography.caption,
                    ),
                  ],
                  const SizedBox(height: TBSpacing.lg),
                  if (vm.isOwner)
                    const TBCard(child: Text('Este resíduo é da sua empresa. Gerencie em "Resíduos".'))
                  else if (vm.interestSent)
                    const TBCard(
                        tone: TBCardTone.mist,
                        child: Text('Interesse enviado. Aguarde a resposta do fornecedor.'))
                  else if (vm.canShowInterest)
                    TBButton(
                      label: 'Tenho interesse',
                      icon: Icons.handshake_outlined,
                      loading: vm.sending,
                      onPressed: () => _askInterest(context),
                    ),
                  const SizedBox(height: TBSpacing.lg),
                ],
              ),
            ),
          ],
        );
      }(),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: TBSpacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(label, style: TBTypography.caption.copyWith(color: TBColors.textSecondary))),
            Expanded(child: Text(value, style: TBTypography.bodyText)),
          ],
        ),
      );
}

/// Bottom sheet de interesse: dono do próprio controller.
class _InterestSheet extends StatefulWidget {
  const _InterestSheet();

  @override
  State<_InterestSheet> createState() => _InterestSheetState();
}

class _InterestSheetState extends State<_InterestSheet> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          TBSpacing.lg, TBSpacing.lg, TBSpacing.lg, MediaQuery.of(context).viewInsets.bottom + TBSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Demonstrar interesse', style: TBTypography.title),
          const SizedBox(height: TBSpacing.sm),
          TBTextField(
            label: 'Mensagem para o fornecedor (opcional)',
            hint: 'Ex.: frequência de retirada, uso pretendido...',
            controller: _message,
            maxLines: 3,
          ),
          const SizedBox(height: TBSpacing.md),
          TBButton(
            label: 'Enviar interesse',
            icon: Icons.send,
            onPressed: () => Navigator.of(context).pop(_message.text),
          ),
        ],
      ),
    );
  }
}
