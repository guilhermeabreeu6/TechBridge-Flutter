import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';
import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Tema Material 3 do TechBridge.
abstract final class TBTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: TBColors.slate,
      primary: TBColors.slate,
      onPrimary: TBColors.white,
      secondary: TBColors.eco,
      onSecondary: TBColors.white,
      surface: TBColors.white,
      onSurface: TBColors.textPrimary,
      error: TBColors.danger,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(TBRadius.md),
      borderSide: const BorderSide(color: TBColors.border),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: TBColors.background,
      fontFamily: TBTypography.body,
      textTheme: TBTypography.textTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: TBColors.slate,
        foregroundColor: TBColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TBTypography.title.copyWith(color: TBColors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: TBColors.white,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: TBColors.slate, width: 2)),
        errorBorder: border.copyWith(
            borderSide: const BorderSide(color: TBColors.danger)),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: TBSpacing.md, vertical: TBSpacing.sm),
        labelStyle: TBTypography.bodyText.copyWith(color: TBColors.textSecondary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: TBColors.white,
        indicatorColor: TBColors.mist,
        labelTextStyle: WidgetStatePropertyAll(
            TBTypography.caption.copyWith(color: TBColors.textPrimary)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: TBColors.ink,
      ),
      dividerTheme: const DividerThemeData(color: TBColors.border, space: 1),
    );
  }
}
