import 'package:flutter/material.dart';

/// Admin Panel palette — matches the vendor app's [AppColors] exactly
/// (same "Professional Trust" teal/emerald palette) so both halves of the
/// product read as one system. Kept as its own token set rather than a
/// direct import so the two modules stay independently buildable, not
/// because the colors themselves differ.
class AdminColors {
  AdminColors._();

  static const Color primary = Color(0xFF2C687B);
  static const Color primaryContainer = Color(0xFF24586B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF8CC7C4);

  // Tertiary (positive / accent) — deep teal for visibility, aqua on dark.
  static const Color tertiary = Color(0xFF2C687B);
  static const Color tertiaryContainer = Color(0xFF1E4E5E);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onTertiaryContainer = Color(0xFF8CC7C4);

  /// Accent text on light fills — the deep teal, readable as words.
  static const Color tertiaryText = Color(0xFF2C687B);

  static const Color error = Color(0xFFDB1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF93000A);

  /// Warning accent — for "ACTION REQ" / pending-review states, distinct from
  /// both tertiary (accent) and error (destructive).
  static const Color warning = Color(0xFFB25E00);
  static const Color warningContainer = Color(0xFFFFDDB3);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F6F6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFE1EAEA);

  static const Color outline = Color(0xFF6F7B7B);
  static const Color outlineVariant = Color(0xFFC6D2D2);

  static const Color onSurface = Color(0xFF171C1C);
  static const Color onSurfaceVariant = Color(0xFF3F4949);
}
