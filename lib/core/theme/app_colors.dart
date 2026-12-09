import 'package:flutter/material.dart';

/// FieldTrack colour tokens.
/// The four original names are kept, so existing screens still compile.
class AppColors {
  AppColors._();

  // Brand
  static const Color card = surface;
  static const Color primary = Color(0xFF0F4C5C);
  static const Color primaryDark = Color(0xFF0A3641);
  static const Color primaryLight = Color(0xFFE3F0F2);
  static const Color accent = Color(0xFFE8A33D);
  static const Color onAccent = Color(0xFF2A1A00);

  // Surfaces
  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E7EC);

  // Text
  static const Color text = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF475467);
  static const Color textHint = Color(0xFF98A2B3);

  // Status
  static const Color success = Color(0xFF12B76A);
  static const Color successBg = Color(0xFFE7F8F0);
  static const Color warning = Color(0xFFF79009);
  static const Color warningBg = Color(0xFFFEF3E0);
  static const Color error = Color(0xFFF04438);
  static const Color errorBg = Color(0xFFFDECEB);
  static const Color leave = Color(0xFF7A5AF8);
  static const Color leaveBg = Color(0xFFEFEBFE);

  // Backwards-compatible aliases (your original names)
  static const Color primaryColor = primary;
  static const Color backgroundColor = background;
  static const Color textColor = text;
  static const Color secondaryTextColor = textSecondary;
}
