import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/labels.dart';
import '../../core/validators.dart';
import '../../data/models/residue.dart';
import '../../data/repositories/residue_repository.dart';
import '../../data/services/session_store.dart';
import 'residue_form_view_model.dart';

class ResidueFormScreen extends StatelessWidget {
  const ResidueFormScreen({super.key, this.residue});

  final Residue? residue;

  @override
  Widget build(BuildContext context) {
    final company = context.read<SessionStore>().company;
    return ChangeNotifierProvider(
      create: (c) => ResidueFormViewModel(
        c.read<ResidueRepository>(),
        editing: residue,
        defaultCity: company?.city,
        defaultState: company?.state,
      )..setQuantity('${residue?.quantity ?? ''}'),
      child: const _FormView(),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _description, _quantity, _city, _uf;

  @override
  void initState() {
    super.initState();
    final vm = context.read<ResidueFormViewModel>();
    final r = vm.editing;
    _title = TextEditingController(text: r?.title);
    _description = TextEditingController(text: r?.description);
    _quantity = TextEditingController(text: r == null ? '' : Fmt.number(r.quantity).replaceAll('.', ''));
    _city = TextEditingController(text: vm.city);
    _uf = TextEditingController(text: vm.state);
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _quantity, _city, _uf]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final vm = context.read<ResidueFormViewModel>();
    final ok = await vm.save(ResidueInput(
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      materialType: vm.material,
      quantity: double.parse(_quantity.text.replaceAll(',', '.')),
      unit: vm.unit,
      city: _city.text.trim(),
      state: _uf.text.trim(),
    ));
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ResidueFormViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(vm.isEditing ? 'Editar resíduo' : 'Novo resíduo')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(TBSpacing.lg),
          children: [
            const TBSectionHeader(overline: 'Cadastro técnico', title: 'Dados do subproduto'),
            TBTextField(
                label: 'Título',
                hint: 'Ex.: Retalhos de aço carbono',
                controller: _title,
                validator: (v) => Validators.minLength(v, 2, 'Título')),
            const SizedBox(height: TBSpacing.sm),
            TBTextField(
                label: 'Descrição técnica',
                hint: 'Composição, granulometria, contaminantes, embalagem...',
                controller: _description,
                maxLines: 3),
            const SizedBox(height: TBSpacing.sm),
            Text('Material', style: TBTypography.subtitle.copyWith(fontSize: 14)),
            const SizedBox(height: TBSpacing.xxs),
            DropdownButtonFormField<String>(
              initialValue: Labels.materials.containsKey(vm.material) ? vm.material : 'other',
              items: [
                for (final e in Labels.materials.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => vm.setMaterial(v!),
            ),
            const SizedBox(height: TBSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TBTextField(
                    label: 'Quantidade',
                    controller: _quantity,
                    validator: Validators.positiveNumber,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: vm.setQuantity,
                  ),
                ),
                const SizedBox(width: TBSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Unidade', style: TBTypography.subtitle.copyWith(fontSize: 14)),
                      const SizedBox(height: TBSpacing.xxs),
                      DropdownButtonFormField<String>(
                        initialValue: vm.unit,
                        items: [
                          for (final e in Labels.units.entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: (v) => vm.setUnit(v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: TBSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 3,
                    child: TBTextField(
                        label: 'Cidade',
                        controller: _city,
                        validator: (v) => Validators.minLength(v, 2, 'Cidade'))),
                const SizedBox(width: TBSpacing.sm),
                Expanded(child: TBTextField(label: 'UF', controller: _uf, validator: Validators.uf)),
              ],
            ),
            const SizedBox(height: TBSpacing.lg),
            TBMetricCard(
              label: 'Estimativa de CO₂ evitado quando este lote for reaproveitado',
              value: Fmt.number(double.parse(vm.co2Preview.toStringAsFixed(0))),
              unit: 'kg CO₂',
              icon: Icons.eco,
              highlight: true,
            ),
            if (vm.error != null) ...[
              const SizedBox(height: TBSpacing.sm),
              Text(vm.error!, style: TBTypography.bodyText.copyWith(color: TBColors.danger)),
            ],
            const SizedBox(height: TBSpacing.lg),
            TBButton(
              label: vm.isEditing ? 'Salvar alterações' : 'Publicar no marketplace',
              loading: vm.loading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
