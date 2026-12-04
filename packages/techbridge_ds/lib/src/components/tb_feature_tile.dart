import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Faixa escura com borda clara (slide 4: "Redução de custos logísticos").
class TBFeatureTile extends StatelessWidget {
  const TBFeatureTile({super.key, required this.title, this.subtitle, this.icon, this.onTap});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TBColors.ink,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TBRadius.md),
        side: const BorderSide(color: TBColors.border, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TBSpacing.md, vertical: TBSpacing.sm + 2),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: TBColors.white, size: 22),
                const SizedBox(width: TBSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TBTypography.subtitle.copyWith(color: TBColors.white)),
                    if (subtitle != null)
                      Text(subtitle!,
                          style: TBTypography.caption.copyWith(color: TBColors.textOnDarkMuted)),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right, color: TBColors.white),
            ],
          ),
        ),
      ),
    );
  }
}
