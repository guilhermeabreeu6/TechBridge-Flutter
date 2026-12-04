import 'package:flutter/material.dart';

/// Paleta oficial (baseada nos slides do pitch).
abstract final class TBColors {
  // Marca
  static const slate = Color(0xFF44546A); // fundo principal dos slides
  static const slateDark = Color(0xFF2F3B4C);
  static const slateLight = Color(0xFF6B7A90);
  static const mist = Color(0xFFE1E1EB); // cards claros dos slides
  static const ink = Color(0xFF111116); // cards escuros (slide 4)
  static const white = Color(0xFFFFFFFF);
  static const background = Color(0xFFF4F4F8);

  // Texto
  static const textPrimary = Color(0xFF15181E);
  static const textSecondary = Color(0xFF4D5562);
  static const textOnDark = Color(0xFFFFFFFF);
  static const textOnDarkMuted = Color(0xFFD5DAE3);

  // Semânticas
  static const eco = Color(0xFF4F8A68); // impacto ambiental / CO₂
  static const ecoSoft = Color(0xFFDCEBE1);
  static const success = Color(0xFF3F7D58);
  static const warning = Color(0xFFB7871C);
  static const warningSoft = Color(0xFFF5EBD3);
  static const danger = Color(0xFFB04545);
  static const dangerSoft = Color(0xFFF4DCDC);
  static const info = slate;
  static const infoSoft = Color(0xFFDDE3EC);

  static const border = Color(0xFFC9CCD8);
}
