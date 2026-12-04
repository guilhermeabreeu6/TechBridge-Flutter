import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';
import 'tb_card.dart';

/// Card de indicador numérico (dashboard / impacto).
class TBMetricCard extends StatelessWidget {
  const TBMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.unit,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? unit;
  final IconData? icon;

  /// Destaque ecológico (fundo verde) para métricas de CO₂.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final fg = highlight ? TBColors.white : TBColors.textPrimary;
    final muted = highlight ? TBColors.ecoSoft : TBColors.textSecondary;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: highlight ? TBColors.white : TBColors.slate, size: 22),
          const SizedBox(height: TBSpacing.xs),
        ],
        Text.rich(
          TextSpan(children: [
            TextSpan(text: value, style: TBTypography.metric.copyWith(color: fg)),
            if (unit != null)
              TextSpan(text: ' $unit', style: TBTypography.caption.copyWith(color: muted)),
          ]),
        ),
        const SizedBox(height: TBSpacing.xxs),
        Text(label, style: TBTypography.caption.copyWith(color: muted)),
      ],
    );
    if (highlight) {
      return Container(
        padding: const EdgeInsets.all(TBSpacing.md),
        decoration: BoxDecoration(
            color: TBColors.eco, borderRadius: BorderRadius.circular(TBRadius.md)),
        child: content,
      );
    }
    return TBCard(tone: TBCardTone.mist, child: content);
  }
}
