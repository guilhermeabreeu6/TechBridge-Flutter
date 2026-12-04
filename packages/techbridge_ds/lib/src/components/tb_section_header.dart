import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Cabeçalho de seção no estilo dos slides: overline em caixa alta + título serifado.
class TBSectionHeader extends StatelessWidget {
  const TBSectionHeader({super.key, required this.title, this.overline, this.trailing, this.onDark = false});

  final String title;
  final String? overline;
  final Widget? trailing;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? TBColors.textOnDark : TBColors.textPrimary;
    final muted = onDark ? TBColors.textOnDarkMuted : TBColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: TBSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null)
                  Text(overline!.toUpperCase(), style: TBTypography.overline.copyWith(color: muted)),
                Text(title, style: TBTypography.title.copyWith(color: fg)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
