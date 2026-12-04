import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/validators.dart';
import '../../data/repositories/auth_repository.dart';
import 'login_view_model.dart';
import 'register_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LoginViewModel(c.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: LoginViewModel.demoEmail);
  final _password = TextEditingController(text: LoginViewModel.demoPassword);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await context.read<LoginViewModel>().login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();
    return Scaffold(
      backgroundColor: TBColors.slate,
      body: SafeArea(
        child: ListView(
          children: [
            const TBHeroHeader(
              overline: 'Tech Bridge',
              title: 'LoopIndustrial',
              description: 'Conectando resíduos a oportunidades. O marketplace B2B da economia circular.',
            ),
            Container(
              decoration: const BoxDecoration(
                color: TBColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(TBRadius.lg)),
              ),
              padding: const EdgeInsets.all(TBSpacing.lg),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Entrar', style: TBTypography.headline),
                    const SizedBox(height: TBSpacing.md),
                    TBTextField(
                      label: 'E-mail',
                      controller: _email,
                      validator: Validators.email,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.mail_outline,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: TBSpacing.sm),
                    TBTextField(
                      label: 'Senha',
                      controller: _password,
                      validator: Validators.password,
                      obscure: true,
                      prefixIcon: Icons.lock_outline,
                    ),
                    if (vm.error != null) ...[
                      const SizedBox(height: TBSpacing.sm),
                      Text(vm.error!, style: TBTypography.bodyText.copyWith(color: TBColors.danger)),
                    ],
                    const SizedBox(height: TBSpacing.lg),
                    TBButton(label: 'Entrar', loading: vm.loading, onPressed: _submit),
                    const SizedBox(height: TBSpacing.xs),
                    TBButton(
                      label: 'Criar conta da empresa',
                      variant: TBButtonVariant.ghost,
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    ),
                    const SizedBox(height: TBSpacing.md),
                    TBCard(
                      tone: TBCardTone.mist,
                      child: Text(
                        'Conta demo: ${LoginViewModel.demoEmail} · senha ${LoginViewModel.demoPassword}',
                        style: TBTypography.caption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
