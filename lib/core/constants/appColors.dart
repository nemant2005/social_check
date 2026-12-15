import 'package:flutter/material.dart';

/// SINGLE SOURCE OF TRUTH for every colour in Social Check.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF3B1FA8);
  static const Color primaryDark = Color(0xFF170B52);
  static const Color primaryLight = Color(0xFF8B5CF6);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFE4DAFF);
  static const Color onAccent = Color(0xFF170B52);

  // Backgrounds & surfaces
  static const Color background = Color(0xFFF8F6FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0EBFF);

  // Text
  static const Color textPrimary = Color(0xFF170B52);
  static const Color textSecondary = Color(0xFF6B6690);
  static const Color textHint = Color(0xFF9C97BC);

  // Lines / disabled
  static const Color border = Color(0xFFE2DCF5);
  static const Color divider = Color(0xFFE2DCF5);
  static const Color disabled = Color(0xFFC9C3E3);

  // Status
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE74C3C);
  static const Color onError = Color(0xFFFFFFFF);

  static const Color instagramPurple = Color(0xFF833AB4);
  static const Color instagramYellow = Color(0xFFFCAF45);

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