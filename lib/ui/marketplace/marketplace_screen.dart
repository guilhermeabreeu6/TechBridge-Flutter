import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/labels.dart';
import '../../data/repositories/residue_repository.dart';
import '../residue_detail/residue_detail_screen.dart';
import '../widgets/residue_card.dart';
import 'marketplace_view_model.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => MarketplaceViewModel(c.read<ResidueRepository>())..load(),
      child: const _MarketplaceView(),
    );
  }
}

class _MarketplaceView extends StatelessWidget {
  const _MarketplaceView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MarketplaceViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace')),
      body: Column(
        children: [
          Container(
            color: TBColors.slate,
            padding: const EdgeInsets.fromLTRB(TBSpacing.md, 0, TBSpacing.md, TBSpacing.sm),
            child: TextField(
              onSubmitted: vm.setSearch,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar resíduos (ex.: aço, retalho)',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: TBSpacing.md, vertical: TBSpacing.xs),
              children: [
                _chip(context, null, 'Todos'),
                for (final e in Labels.materials.entries.where((e) => e.key != 'other'))
                  _chip(context, e.key, e.value),
              ],
            ),
          ),
          Expanded(child: _list(context, vm)),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String? key, String label) {
    final vm = context.read<MarketplaceViewModel>();
    return Padding(
      padding: const EdgeInsets.only(right: TBSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: vm.material == key,
        selectedColor: TBColors.mist,
        onSelected: (_) => vm.setMaterial(key),
      ),
    );
  }

  Widget _list(BuildContext context, MarketplaceViewModel vm) {
    if (vm.loading && vm.residues.isEmpty) return const TBLoading();
    if (vm.error != null) return TBErrorView(message: vm.error!, onRetry: vm.load);
    if (vm.residues.isEmpty) {
      return const TBEmptyState(
        icon: Icons.search_off,
        title: 'Nenhum resíduo encontrado',
        message: 'Tente outro termo ou material.',
      );
    }
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.separated(
        padding: const EdgeInsets.all(TBSpacing.md),
        itemCount: vm.residues.length,
        separatorBuilder: (_, _) => const SizedBox(height: TBSpacing.xs),
        itemBuilder: (context, i) {
          final r = vm.residues[i];
          return ResidueCard(
            residue: r,
            onTap: () async {
              await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ResidueDetailScreen(residueId: r.id)));
              vm.load();
            },
          );
        },
      ),
    );
  }
}
