import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';

enum TBCardTone { light, mist, dark }

/// Card base. `mist` reproduz os cards lavanda dos slides; `dark` os grafite.
class TBCard extends StatelessWidget {
  const TBCard({
    super.key,
    required this.child,
    this.onTap,
    this.tone = TBCardTone.light,
    this.padding = const EdgeInsets.all(TBSpacing.md),
  });

  final Widget child;
  final VoidCallback? onTap;
  final TBCardTone tone;
  final EdgeInsetsGeometry padding;

  Color get _bg => switch (tone) {
        TBCardTone.light => TBColors.white,
        TBCardTone.mist => TBColors.mist,
        TBCardTone.dark => TBColors.ink,
      };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _bg,
      borderRadius: BorderRadius.circular(TBRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: tone == TBCardTone.light
              ? BoxDecoration(
                  border: Border.all(color: TBColors.mist),
                  borderRadius: BorderRadius.circular(TBRadius.md),
                )
              : null,
          child: DefaultTextStyle.merge(
            style: TextStyle(
                color: tone == TBCardTone.dark ? TBColors.textOnDark : TBColors.textPrimary),
            child: child,
          ),
        ),
      ),
    );
  }
}
