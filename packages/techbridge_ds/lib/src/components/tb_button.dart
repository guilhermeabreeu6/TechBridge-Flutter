import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

enum TBButtonVariant { primary, secondary, eco, ghost, danger }

/// Botão padrão do DS. Mostra spinner quando [loading] = true.
class TBButton extends StatelessWidget {
  const TBButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = TBButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final TBButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expanded;

  (Color bg, Color fg, BorderSide side) get _colors => switch (variant) {
        TBButtonVariant.primary => (TBColors.slate, TBColors.white, BorderSide.none),
        TBButtonVariant.secondary =>
          (Colors.transparent, TBColors.slate, const BorderSide(color: TBColors.slate, width: 1.5)),
        TBButtonVariant.eco => (TBColors.eco, TBColors.white, BorderSide.none),
        TBButtonVariant.ghost => (Colors.transparent, TBColors.slate, BorderSide.none),
        TBButtonVariant.danger => (TBColors.danger, TBColors.white, BorderSide.none),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = _colors;
    final child = loading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: TBSpacing.xs)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    final button = TextButton(
      onPressed: loading ? null : onPressed,
      style: TextButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg == Colors.transparent ? null : bg.withValues(alpha: 0.5),
        disabledForegroundColor: fg.withValues(alpha: 0.7),
        textStyle: TBTypography.button,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: TBSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TBRadius.md),
          side: side,
        ),
      ),
      child: child,
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
