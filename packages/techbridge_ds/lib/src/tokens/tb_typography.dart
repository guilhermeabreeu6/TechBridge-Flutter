import 'package:flutter/material.dart';

import 'tb_colors.dart';

/// Tipografia: Playfair Display (títulos) + Open Sans (texto).
abstract final class TBTypography {
  static const _pkg = 'techbridge_ds';
  static const display = 'PlayfairDisplay';
  static const body = 'OpenSans';

  static const displayLarge = TextStyle(
      fontFamily: display, package: _pkg, fontSize: 34, height: 1.15, fontWeight: FontWeight.w400);
  static const headline = TextStyle(
      fontFamily: display, package: _pkg, fontSize: 26, height: 1.2, fontWeight: FontWeight.w400);
  static const title = TextStyle(
      fontFamily: display, package: _pkg, fontSize: 20, height: 1.25, fontWeight: FontWeight.w700);
  static const subtitle = TextStyle(
      fontFamily: body, package: _pkg, fontSize: 16, height: 1.4, fontWeight: FontWeight.w600);
  static const bodyText = TextStyle(
      fontFamily: body, package: _pkg, fontSize: 14, height: 1.5, fontWeight: FontWeight.w400);
  static const caption = TextStyle(
      fontFamily: body, package: _pkg, fontSize: 12, height: 1.4, fontWeight: FontWeight.w400);
  static const overline = TextStyle(
      fontFamily: body, package: _pkg, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w600);
  static const button = TextStyle(
      fontFamily: body, package: _pkg, fontSize: 15, fontWeight: FontWeight.w600);
  static const metric = TextStyle(
      fontFamily: display, package: _pkg, fontSize: 28, fontWeight: FontWeight.w700);

  static TextTheme textTheme({Color color = TBColors.textPrimary}) => TextTheme(
        displayLarge: displayLarge.copyWith(color: color),
        headlineMedium: headline.copyWith(color: color),
        titleLarge: title.copyWith(color: color),
        titleMedium: subtitle.copyWith(color: color),
        bodyLarge: bodyText.copyWith(fontSize: 16, color: color),
        bodyMedium: bodyText.copyWith(color: color),
        bodySmall: caption.copyWith(color: TBColors.textSecondary),
        labelLarge: button.copyWith(color: color),
        labelSmall: overline.copyWith(color: TBColors.textSecondary),
      );
}
