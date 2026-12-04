import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

enum TBStatusTone { neutral, info, success, warning, danger, eco }

/// Selo de status (ex.: disponível, reservado, pendente).
class TBStatusChip extends StatelessWidget {
  const TBStatusChip({super.key, required this.label, this.tone = TBStatusTone.neutral});

  final String label;
  final TBStatusTone tone;

  (Color, Color) get _colors => switch (tone) {
        TBStatusTone.neutral => (TBColors.mist, TBColors.textSecondary),
        TBStatusTone.info => (TBColors.infoSoft, TBColors.slateDark),
        TBStatusTone.success => (TBColors.ecoSoft, TBColors.success),
        TBStatusTone.eco => (TBColors.ecoSoft, TBColors.eco),
        TBStatusTone.warning => (TBColors.warningSoft, TBColors.warning),
        TBStatusTone.danger => (TBColors.dangerSoft, TBColors.danger),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: TBSpacing.xs + 2, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(TBRadius.pill)),
      child: Text(label,
          style: TBTypography.caption.copyWith(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}
