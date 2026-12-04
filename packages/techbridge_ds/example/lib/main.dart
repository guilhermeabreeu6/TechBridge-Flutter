import 'package:flutter/material.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

void main() => runApp(const DSCatalogApp());

/// Sample app: vitrine de tokens e componentes do Design System.
class DSCatalogApp extends StatelessWidget {
  const DSCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TechBridge DS',
      debugShowCheckedModeBanner: false,
      theme: TBTheme.light(),
      home: const CatalogPage(),
    );
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  bool _loading = false;

  void _simulate() {
    setState(() => _loading = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TechBridge Design System')),
      body: ListView(
        children: [
          const TBHeroHeader(
            overline: 'Tech Bridge',
            title: 'Conectando resíduos a oportunidades.',
            description: 'Catálogo de tokens e componentes do LoopIndustrial.',
          ),
          Padding(
            padding: const EdgeInsets.all(TBSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TBSectionHeader(overline: 'Tokens', title: 'Cores'),
                Wrap(spacing: TBSpacing.xs, runSpacing: TBSpacing.xs, children: const [
                  _Swatch('slate', TBColors.slate),
                  _Swatch('slateDark', TBColors.slateDark),
                  _Swatch('mist', TBColors.mist),
                  _Swatch('ink', TBColors.ink),
                  _Swatch('eco', TBColors.eco),
                  _Swatch('warning', TBColors.warning),
                  _Swatch('danger', TBColors.danger),
                  _Swatch('background', TBColors.background),
                ]),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Tokens', title: 'Tipografia'),
                Text('Display Large', style: TBTypography.displayLarge),
                Text('Headline', style: TBTypography.headline),
                Text('Title', style: TBTypography.title),
                Text('Subtitle', style: TBTypography.subtitle),
                Text('Body — texto corrido do app.', style: TBTypography.bodyText),
                Text('Caption', style: TBTypography.caption),
                Text('OVERLINE', style: TBTypography.overline),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Botões'),
                TBButton(label: 'Primário', onPressed: _simulate, loading: _loading),
                const SizedBox(height: TBSpacing.xs),
                TBButton(label: 'Secundário', variant: TBButtonVariant.secondary, onPressed: () {}),
                const SizedBox(height: TBSpacing.xs),
                TBButton(
                    label: 'Eco (CO₂)',
                    icon: Icons.eco_outlined,
                    variant: TBButtonVariant.eco,
                    onPressed: () {}),
                const SizedBox(height: TBSpacing.xs),
                TBButton(label: 'Perigo', variant: TBButtonVariant.danger, onPressed: () {}),
                const SizedBox(height: TBSpacing.xs),
                TBButton(label: 'Ghost', variant: TBButtonVariant.ghost, onPressed: () {}),
                const SizedBox(height: TBSpacing.xs),
                const TBButton(label: 'Desabilitado'),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Campos'),
                const TBTextField(label: 'E-mail', hint: 'empresa@exemplo.com', prefixIcon: Icons.mail_outline),
                const SizedBox(height: TBSpacing.sm),
                const TBTextField(label: 'Senha', obscure: true, prefixIcon: Icons.lock_outline),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Status'),
                const Wrap(spacing: TBSpacing.xs, runSpacing: TBSpacing.xs, children: [
                  TBStatusChip(label: 'Disponível', tone: TBStatusTone.success),
                  TBStatusChip(label: 'Reservado', tone: TBStatusTone.warning),
                  TBStatusChip(label: 'Vendido', tone: TBStatusTone.info),
                  TBStatusChip(label: 'Rejeitado', tone: TBStatusTone.danger),
                  TBStatusChip(label: 'Inativo'),
                ]),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Cards'),
                const TBCard(child: Text('Card claro (light)')),
                const SizedBox(height: TBSpacing.xs),
                const TBCard(tone: TBCardTone.mist, child: Text('Card lavanda (mist)')),
                const SizedBox(height: TBSpacing.xs),
                const TBCard(tone: TBCardTone.dark, child: Text('Card grafite (dark)')),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Métricas'),
                const Row(children: [
                  Expanded(
                      child: TBMetricCard(
                          label: 'CO₂ evitado', value: '1.240', unit: 'kg', icon: Icons.eco, highlight: true)),
                  SizedBox(width: TBSpacing.xs),
                  Expanded(
                      child: TBMetricCard(
                          label: 'Resíduos ativos', value: '8', icon: Icons.inventory_2_outlined)),
                ]),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Feature tiles'),
                const TBFeatureTile(title: 'Redução de custos logísticos', icon: Icons.local_shipping_outlined),
                const SizedBox(height: TBSpacing.xs),
                TBFeatureTile(
                    title: 'Rastreabilidade completa',
                    subtitle: 'Com ação (onTap)',
                    icon: Icons.route_outlined,
                    onTap: () {}),
                const SizedBox(height: TBSpacing.lg),
                const TBSectionHeader(overline: 'Componentes', title: 'Estados'),
                const SizedBox(height: 120, child: TBLoading()),
                const TBEmptyState(
                    title: 'Nenhum resíduo cadastrado', message: 'Cadastre seu primeiro resíduo.'),
                TBErrorView(message: 'Falha de conexão com o servidor.', onRetry: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color);
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 72,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(TBRadius.sm),
          border: Border.all(color: TBColors.border),
        ),
      ),
      Text(name, style: TBTypography.caption),
    ]);
  }
}
