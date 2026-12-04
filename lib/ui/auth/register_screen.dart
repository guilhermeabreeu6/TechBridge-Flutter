import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/validators.dart';
import '../../data/models/company.dart';
import '../../data/repositories/auth_repository.dart';
import 'register_view_model.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => RegisterViewModel(c.read<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _city = TextEditingController();
  final _uf = TextEditingController();
  final _industry = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _city, _uf, _industry]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<RegisterViewModel>().register(RegisterRequest(
          companyName: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          city: _city.text.trim(),
          state: _uf.text.trim(),
          industry: _industry.text.trim(),
        ));
    // Sessão iniciada: o AuthGate troca para a Home; fecha o cadastro.
    if (ok && mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro da empresa')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(TBSpacing.lg),
          children: [
            const TBSectionHeader(overline: 'Comece agora', title: 'Transforme descarte em receita'),
            TBTextField(
                label: 'Razão social',
                controller: _name,
                validator: (v) => Validators.minLength(v, 2, 'Razão social')),
            const SizedBox(height: TBSpacing.sm),
            TBTextField(
                label: 'E-mail corporativo',
                controller: _email,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: TBSpacing.sm),
            TBTextField(
                label: 'Senha', controller: _password, validator: Validators.password, obscure: true),
            const SizedBox(height: TBSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TBTextField(
                      label: 'Cidade',
                      controller: _city,
                      validator: (v) => Validators.minLength(v, 2, 'Cidade')),
                ),
                const SizedBox(width: TBSpacing.sm),
                Expanded(child: TBTextField(label: 'UF', controller: _uf, validator: Validators.uf)),
              ],
            ),
            const SizedBox(height: TBSpacing.sm),
            TBTextField(
                label: 'Setor industrial',
                hint: 'Ex.: Metalurgia, Têxtil, Construção civil',
                controller: _industry,
                validator: (v) => Validators.minLength(v, 2, 'Setor')),
            if (vm.error != null) ...[
              const SizedBox(height: TBSpacing.sm),
              Text(vm.error!, style: TBTypography.bodyText.copyWith(color: TBColors.danger)),
            ],
            const SizedBox(height: TBSpacing.lg),
            TBButton(label: 'Cadastrar e entrar', loading: vm.loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
