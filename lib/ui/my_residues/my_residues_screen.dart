import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';
import '../residue_detail/residue_detail_screen.dart';
import '../residue_form/residue_form_screen.dart';
import '../widgets/residue_card.dart';
import 'my_residues_view_model.dart';

enum _Action { edit, toggle, delete }

class MyResiduesScreen extends StatelessWidget {
  const MyResiduesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => MyResiduesViewModel(c.read<ResidueRepository>())..load(),
      child: const _MyResiduesView(),
    );
  }
}

class _MyResiduesView extends StatelessWidget {
  const _MyResiduesView();

  Future<void> _openForm(BuildContext context, [Residue? residue]) async {
    final vm = context.read<MyResiduesViewModel>();
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => ResidueFormScreen(residue: residue)));
    if (saved == true) vm.load();
  }

  Future<void> _onAction(BuildContext context, Residue r, _Action action) async {
    final vm = context.read<MyResiduesViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    String? error;
    switch (action) {
      case _Action.edit:
        return _openForm(context, r);
      case _Action.toggle:
        error = await vm.toggleActive(r);
      case _Action.delete:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: const Text('Excluir resíduo?'),
            content: Text('"${r.title}" será removido do marketplace.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancelar')),
              TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Excluir')),
            ],
          ),
        );
        if (confirm != true) return;
        error = await vm.delete(r);
    }
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Resíduo atualizado.')));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyResiduesViewModel>();
    Widget body;
    if (vm.loading && vm.residues.isEmpty) {
      body = const TBLoading();
    } else if (vm.error != null) {
      body = TBErrorView(message: vm.error!, onRetry: vm.load);
    } else if (vm.residues.isEmpty) {
      body = TBEmptyState(
        title: 'Nenhum resíduo cadastrado',
        message: 'Cadastre subprodutos da sua operação e transforme descarte em receita.',
        action: TBButton(label: 'Cadastrar resíduo', expanded: false, onPressed: () => _openForm(context)),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: vm.load,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(TBSpacing.md, TBSpacing.md, TBSpacing.md, 96),
          itemCount: vm.residues.length,
          separatorBuilder: (_, _) => const SizedBox(height: TBSpacing.xs),
          itemBuilder: (context, i) {
            final r = vm.residues[i];
            final editable = r.status == ResidueStatus.available || r.status == ResidueStatus.inactive;
            return ResidueCard(
              residue: r,
              showCompany: false,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => ResidueDetailScreen(residueId: r.id))),
              trailing: editable
                  ? PopupMenuButton<_Action>(
                      tooltip: 'Ações',
                      onSelected: (a) => _onAction(context, r, a),
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: _Action.edit, child: Text('Editar')),
                        PopupMenuItem(
                            value: _Action.toggle,
                            child: Text(r.status == ResidueStatus.inactive ? 'Reativar' : 'Inativar')),
                        const PopupMenuItem(value: _Action.delete, child: Text('Excluir')),
                      ],
                    )
                  : null,
            );
          },
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Meus resíduos')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: TBColors.eco,
        foregroundColor: TBColors.white,
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo resíduo'),
      ),
    );
  }
}
