import 'package:flutter/material.dart';

/// Application color tokens using a clean light theme with Navy Blue primary
/// and subtle Blue accent.
class AppColors {
  AppColors._();

  // Brand
  static const Color card = surface;
  static const Color primary = Color(0xFF0F294A);
  static const Color primaryDark = Color(0xFF091B33);
  static const Color primaryLight = Color(0xFFEFF4FA);
  static const Color accent = Color(0xFF2563EB);
  static const Color accentLight = Color(0xFFDBEAFE);
  static const Color onAccent = Color(0xFFFFFFFF);

  // Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Text
  static const Color text = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textHint = Color(0xFF94A3B8);

  // Status
  static const Color success = Color(0xFF12B76A);
  static const Color successBg = Color(0xFFE7F8F0);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color leave = Color(0xFF3B82F6);
  static const Color leaveBg = Color(0xFFEFF6FF);

  // Backwards-compatible aliases
  static const Color primaryColor = primary;
  static const Color backgroundColor = background;
  static const Color textColor = text;
  static const Color secondaryTextColor = textSecondary;
}
