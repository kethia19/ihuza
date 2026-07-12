import 'package:flutter/material.dart';

/// Central colour palette for Ihuza, built on African Leadership University's
/// official brand colours. NAVY (#002E6D) is the primary colour (buttons, text,
/// active states); crimson (#D00D2D) is kept as a small accent; white is the
/// surface.
///
/// Keeping every colour in one place (instead of scattering `Color(0x...)`
/// literals across widgets) is a deliberate maintainability decision: the whole
/// app can be re-themed from here, and reviewers can see the design system at a
/// glance.
class AppColors {
  AppColors._(); // Prevent instantiation — this is a static-only container.

  // --- Brand (ALU) ---------------------------------------------------------
  /// ALU navy — primary action colour: buttons, active nav, links, and text.
  static const Color primary = Color(0xFF002E6D);
  static const Color primaryDark = Color(0xFF001E4D);

  /// Alias kept for readability where "navy" reads clearer than "primary".
  static const Color navy = Color(0xFF002E6D);

  /// ALU crimson — used sparingly as an accent (badges, small highlights).
  static const Color accent = Color(0xFFD00D2D);

  /// Soft navy tint for chip / icon backgrounds and selected states.
  static const Color primarySoft = Color(0xFFE4EAF5);

  /// Brand gradient (navy → crimson) for the brand mark, avatars, the welcome
  /// background and the "Recommended" hero card — blends both ALU colours.
  static const List<Color> heroGradient = [
    Color(0xFF002E6D), // navy
    Color(0xFFD00D2D), // crimson
  ];

  /// Soft crimson tint, pairs with [accent] for accent chips / highlights.
  static const Color accentSoft = Color(0xFFFCE7EB);

  // --- Surfaces ------------------------------------------------------------
  static const Color background = Color(0xFFF6F7F9); // near-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1F3F6); // search bar, filter chips

  // --- Text ----------------------------------------------------------------
  /// Navy for primary text — on-brand and high-contrast on white.
  static const Color textPrimary = Color(0xFF002E6D);
  static const Color textSecondary = Color(0xFF5B6472);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // --- Borders / dividers --------------------------------------------------
  static const Color border = Color(0xFFE6E8EE);

  // --- Status (application lifecycle badges) -------------------------------
  static const Color statusReviewBg = Color(0xFFFFF1DD);
  static const Color statusReviewFg = Color(0xFFB4741A);
  static const Color statusShortlistBg = Color(0xFFDDF5E7);
  static const Color statusShortlistFg = Color(0xFF1E874B);
  static const Color statusClosedBg = Color(0xFFEDEDED);
  static const Color statusClosedFg = Color(0xFF6B6976);
  static const Color statusAcceptedBg = Color(0xFFDCE6F5); // light navy
  static const Color statusAcceptedFg = Color(0xFF002E6D); // navy
}
