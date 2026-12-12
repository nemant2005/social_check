import 'package:flutter/material.dart';

/// SINGLE SOURCE OF TRUTH for every colour in Social Check.
/// Change a colour here and it changes everywhere.
/// Never write Color(0xFF...) or Colors.xxx inside a screen/widget.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF111312);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFE2F65F);
  static const Color onAccent = Color(0xFF111312);

  // Backgrounds & surfaces
  static const Color background = Color(0xFFE9EBE6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF3F4F0);

  // Text
  static const Color textPrimary = Color(0xFF111312);
  static const Color textSecondary = Color(0xFF7C807A);
  static const Color textHint = Color(0xFFA5A8A2);

  // Lines / disabled
  static const Color border = Color(0xFFDDE0D9);
  static const Color divider = Color(0xFFDDE0D9);
  static const Color disabled = Color(0xFFC4C7C0);

  // Status
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE74C3C);
  static const Color onError = Color(0xFFFFFFFF);

  // Platform brand colours
  static const Color instagram = Color(0xFFE1306C);
  static const Color youtube = Color(0xFFFF0000);
  static const Color facebook = Color(0xFF1877F2);
  static const Color x = Color(0xFF111111);
  static const Color whatsapp = Color(0xFF25D366);
  static const Color linkedin = Color(0xFF0A66C2);
  static const Color telegram = Color(0xFF229ED9);
  static const Color reddit = Color(0xFFFF4500);
}