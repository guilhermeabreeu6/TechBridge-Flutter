import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Bloco de destaque em azul ardósia, como a capa do pitch.
class TBHeroHeader extends StatelessWidget {
  const TBHeroHeader({super.key, required this.title, this.overline, this.description, this.child});

  final String title;
  final String? overline;
  final String? description;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: TBColors.slate,
      padding: const EdgeInsets.fromLTRB(TBSpacing.lg, TBSpacing.lg, TBSpacing.lg, TBSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (overline != null)
            Text(overline!.toUpperCase(),
                style: TBTypography.overline.copyWith(color: TBColors.textOnDarkMuted)),
          const SizedBox(height: TBSpacing.xxs),
          Text(title, style: TBTypography.headline.copyWith(color: TBColors.white)),
          if (description != null) ...[
            const SizedBox(height: TBSpacing.xs),
            Text(description!,
                style: TBTypography.bodyText.copyWith(color: TBColors.textOnDarkMuted)),
          ],
          if (child != null) ...[const SizedBox(height: TBSpacing.md), child!],
        ],
      ),
    );
  }
}
