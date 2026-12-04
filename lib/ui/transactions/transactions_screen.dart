import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/impact_calculator.dart';
import '../../core/labels.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/transaction_repository.dart';
import 'transactions_view_model.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => TransactionsViewModel(c.read<TransactionRepository>())..load(),
      child: const _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatelessWidget {
  const _TransactionsView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionsViewModel>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transações'),
          bottom: const TabBar(
            labelColor: TBColors.white,
            unselectedLabelColor: TBColors.textOnDarkMuted,
            indicatorColor: TBColors.white,
            tabs: [Tab(text: 'Vendas'), Tab(text: 'Compras')],
          ),
        ),
        body: () {
          if (vm.loading && vm.sales.isEmpty && vm.purchases.isEmpty) return const TBLoading();
          if (vm.error != null) return TBErrorView(message: vm.error!, onRetry: vm.load);
          return TabBarView(children: [
            _list(vm.sales, sale: true),
            _list(vm.purchases, sale: false),
          ]);
        }(),
      ),
    );
  }

  Widget _list(List<Transaction> items, {required bool sale}) {
    if (items.isEmpty) {
      return TBEmptyState(
        icon: Icons.receipt_long_outlined,
        title: sale ? 'Nenhuma venda concluída' : 'Nenhuma compra concluída',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(TBSpacing.md),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: TBSpacing.xs),
      itemBuilder: (_, i) {
        final t = items[i];
        final other = sale ? t.buyerCompany : t.sellerCompany;
        final co2 = ImpactCalculator.co2SavedKg(t.materialType, t.quantity, t.unit);
        return TBCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Text(t.residue?.title ?? Labels.material(t.materialType), style: TBTypography.subtitle)),
                const TBStatusChip(label: 'Concluída', tone: TBStatusTone.eco),
              ]),
              Text('${Labels.material(t.materialType)} · ${Fmt.quantity(t.quantity, t.unit)} · ${Fmt.date(t.completedAt)}',
                  style: TBTypography.caption.copyWith(color: TBColors.textSecondary)),
              const SizedBox(height: TBSpacing.xxs),
              Text('${sale ? 'Comprador' : 'Fornecedor'}: ${other?.companyName ?? '-'}', style: TBTypography.caption),
              if (t.finalNotes != null) Text('Obs.: ${t.finalNotes}', style: TBTypography.caption),
              const SizedBox(height: TBSpacing.xs),
              Text('${Fmt.kg(co2)} de CO₂ evitado',
                  style: TBTypography.caption.copyWith(color: TBColors.eco, fontWeight: FontWeight.w600)),
            ],
          ),
        );
      },
    );
  }
}
