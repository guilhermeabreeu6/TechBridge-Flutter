import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Estado vazio com ícone, título, descrição e ação opcional.
class TBEmptyState extends StatelessWidget {
  const TBEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inventory_2_outlined,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TBSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: TBColors.slateLight),
            const SizedBox(height: TBSpacing.md),
            Text(title, style: TBTypography.title, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: TBSpacing.xs),
              Text(message!,
                  style: TBTypography.bodyText.copyWith(color: TBColors.textSecondary),
                  textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: TBSpacing.lg), action!],
          ],
        ),
      ),
    );
  }
}
