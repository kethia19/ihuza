import 'package:flutter/material.dart';

/// Central colour palette for Ihuza, extracted from the product mockup.
///
/// Keeping every colour in one place (instead of scattering `Color(0x...)`
/// literals across widgets) is a deliberate maintainability decision: the whole
/// app can be re-themed from here, and reviewers can see the design system at a
/// glance.
class AppColors {
  AppColors._(); // Prevent instantiation — this is a static-only container.

  // --- Brand ---------------------------------------------------------------
  /// Primary violet used for buttons, active nav icons and links.
  static const Color primary = Color(0xFF6D5DF6);
  static const Color primaryDark = Color(0xFF5A47E0);
  static const Color primarySoft = Color(0xFFEDE9FE); // tinted chip / icon bg

  /// Gradient used on the "Recommended" hero card (purple → lavender → peach).
  static const List<Color> heroGradient = [
    Color(0xFF8B7CF6),
    Color(0xFFB57BEE),
    Color(0xFFE9AEC6),
  ];

  // --- Surfaces ------------------------------------------------------------
  static const Color background = Color(0xFFFAF9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF3F2F8); // search bar, filter chips

  // --- Text ----------------------------------------------------------------
  static const Color textPrimary = Color(0xFF16151C);
  static const Color textSecondary = Color(0xFF6B6976);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // --- Borders / dividers --------------------------------------------------
  static const Color border = Color(0xFFEBEAF0);

  // --- Status (application lifecycle badges) -------------------------------
  static const Color statusReviewBg = Color(0xFFFFF1DD);
  static const Color statusReviewFg = Color(0xFFB4741A);
  static const Color statusShortlistBg = Color(0xFFDDF5E7);
  static const Color statusShortlistFg = Color(0xFF1E874B);
  static const Color statusClosedBg = Color(0xFFEDEDED);
  static const Color statusClosedFg = Color(0xFF6B6976);
  static const Color statusAcceptedBg = Color(0xFFDDEBFF);
  static const Color statusAcceptedFg = Color(0xFF2563C9);
}
