import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/labels.dart';
import '../../data/models/interest.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/interest_repository.dart';
import 'interests_view_model.dart';

class InterestsScreen extends StatelessWidget {
  const InterestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => InterestsViewModel(c.read<InterestRepository>())..load(),
      child: const _InterestsView(),
    );
  }
}

class _InterestsView extends StatelessWidget {
  const _InterestsView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InterestsViewModel>();
    final pending = vm.received.where((i) => i.status == InterestStatus.pending).length;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Negociações'),
          bottom: TabBar(
            labelColor: TBColors.white,
            unselectedLabelColor: TBColors.textOnDarkMuted,
            indicatorColor: TBColors.white,
            tabs: [
              Tab(text: pending > 0 ? 'Recebidos ($pending)' : 'Recebidos'),
              const Tab(text: 'Enviados'),
            ],
          ),
        ),
        body: () {
          if (vm.loading && vm.received.isEmpty && vm.sent.isEmpty) return const TBLoading();
          if (vm.error != null) return TBErrorView(message: vm.error!, onRetry: vm.load);
          return TabBarView(children: [
            _InterestList(items: vm.received, received: true),
            _InterestList(items: vm.sent, received: false),
          ]);
        }(),
      ),
    );
  }
}

class _InterestList extends StatelessWidget {
  const _InterestList({required this.items, required this.received});

  final List<Interest> items;
  final bool received;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<InterestsViewModel>();
    if (items.isEmpty) {
      return TBEmptyState(
        icon: Icons.handshake_outlined,
        title: received ? 'Nenhum interesse recebido' : 'Nenhum interesse enviado',
        message: received
            ? 'Quando uma empresa se interessar pelos seus resíduos, aparecerá aqui.'
            : 'Explore o marketplace e conecte-se a fornecedores.',
      );
    }
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.separated(
        padding: const EdgeInsets.all(TBSpacing.md),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: TBSpacing.xs),
        itemBuilder: (context, i) => _InterestCard(interest: items[i], received: received),
      ),
    );
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({required this.interest, required this.received});

  final Interest interest;
  final bool received;

  Future<void> _run(BuildContext context, Future<String?> Function() action, String success) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await action();
    messenger.showSnackBar(SnackBar(content: Text(error ?? success)));
  }

  Future<void> _complete(BuildContext context) async {
    final vm = context.read<InterestsViewModel>();
    final notes = await showDialog<String>(context: context, builder: (_) => const _CompleteDialog());
    if (notes == null || !context.mounted) return;
    await _run(context, () => vm.complete(interest, notes.trim().isEmpty ? null : notes.trim()),
        'Negociação concluída! Transação registrada.');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InterestsViewModel>();
    final busy = vm.busyId == interest.id;
    final other = received ? interest.interestedCompany : interest.ownerCompany;
    final r = interest.residue;
    // Se o resíduo já foi reservado para outra empresa, só resta recusar.
    final residueAvailable = r?.status == ResidueStatus.available;
    final actions = <Widget>[
      if (received && interest.status == InterestStatus.pending) ...[
        Expanded(
          child: TBButton(
            label: 'Recusar',
            variant: TBButtonVariant.secondary,
            loading: busy && !residueAvailable,
            onPressed: busy ? null : () => _run(context, () => vm.reject(interest), 'Interesse recusado.'),
          ),
        ),
        if (residueAvailable) ...[
          const SizedBox(width: TBSpacing.xs),
          Expanded(
            child: TBButton(
              label: 'Aceitar',
              loading: busy,
              onPressed: () => _run(context, () => vm.accept(interest), 'Interesse aceito. Resíduo reservado.'),
            ),
          ),
        ],
      ],
      if (received && interest.status == InterestStatus.accepted)
        Expanded(
          child: TBButton(
            label: 'Concluir negociação',
            icon: Icons.check_circle_outline,
            variant: TBButtonVariant.eco,
            loading: busy,
            onPressed: () => _complete(context),
          ),
        ),
      if (!received && interest.status == InterestStatus.pending)
        Expanded(
          child: TBButton(
            label: 'Cancelar interesse',
            variant: TBButtonVariant.secondary,
            loading: busy,
            onPressed: () => _run(context, () => vm.cancel(interest), 'Interesse cancelado.'),
          ),
        ),
    ];
    return TBCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(r?.title ?? 'Resíduo #${interest.residueId}', style: TBTypography.subtitle)),
            TBStatusChip(
                label: Labels.interestStatus(interest.status), tone: Labels.interestTone(interest.status)),
          ]),
          if (r != null)
            Text('${Labels.material(r.materialType)} · ${Fmt.quantity(r.quantity, r.unit)}',
                style: TBTypography.caption.copyWith(color: TBColors.textSecondary)),
          const SizedBox(height: TBSpacing.xs),
          Row(children: [
            const Icon(Icons.business_outlined, size: 16, color: TBColors.slate),
            const SizedBox(width: TBSpacing.xxs),
            Expanded(
              child: Text(
                '${received ? 'De' : 'Para'}: ${other?.companyName ?? '-'} · ${other?.location ?? ''}',
                style: TBTypography.caption,
              ),
            ),
            Text(Fmt.date(interest.createdAt), style: TBTypography.caption),
          ]),
          if (interest.message != null) ...[
            const SizedBox(height: TBSpacing.xs),
            TBCard(
              tone: TBCardTone.mist,
              padding: const EdgeInsets.all(TBSpacing.sm),
              child: Text('"${interest.message}"', style: TBTypography.bodyText),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: TBSpacing.sm),
            Row(children: actions),
          ],
        ],
      ),
    );
  }
}

/// Diálogo de conclusão: dono do próprio controller (descartado junto com o widget).
class _CompleteDialog extends StatefulWidget {
  const _CompleteDialog();

  @override
  State<_CompleteDialog> createState() => _CompleteDialogState();
}

class _CompleteDialogState extends State<_CompleteDialog> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Concluir negociação'),
      content: TextField(
        controller: _notes,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Observações finais (ex.: data de retirada)'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(context, _notes.text), child: const Text('Concluir')),
      ],
    );
  }
}
