import 'package:flutter/material.dart';

/// Color palette matching the Stitch "Professional Trust" design export
/// exactly — values are taken verbatim from DESIGN.md's frontmatter and the
/// tailwind.config embedded in each screen's code.html (the two agree).
///
/// A near-black deep teal primary (#002c2f) with a lighter teal primary
/// container (#054447), paired with a vibrant emerald accent (#00c071) on a
/// near-white, cool-toned background. Corporate, clean, high-contrast.
class AppColors {
  AppColors._();

  // Brand / primary — a muted steel blue-gray ("Professional Trust" reworked
  // from the original deep teal to a desaturated slate blue). [primary] is the
  // darker contrast anchor (button/label text, solid panels); [primaryContainer]
  // is the medium blue-gray used for most filled surfaces and gradient ends.
  static const Color primary = Color(0xFF2C687B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF24586B);
  static const Color onPrimaryContainer = Color(0xFF8CC7C4);
  static const Color primaryFixed = Color(0xFFC7E7E4);
  static const Color primaryFixedDim = Color(0xFF8CC7C4);
  static const Color onPrimaryFixed = Color(0xFF07222A);
  static const Color onPrimaryFixedVariant = Color(0xFF1E4E5E);
  static const Color inversePrimary = Color(0xFF8CC7C4);
  static const Color surfaceTint = Color(0xFF2C687B);

  // Secondary / accent — soft aqua.
  static const Color secondary = Color(0xFF35707F);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFC8E7E4);
  static const Color onSecondaryContainer = Color(0xFF14424D);
  static const Color secondaryFixed = Color(0xFFC8E7E4);
  static const Color secondaryFixedDim = Color(0xFF9FCFCB);
  static const Color onSecondaryFixed = Color(0xFF07222A);
  static const Color onSecondaryFixedVariant = Color(0xFF1E4E5E);

  // Tertiary (success / positive status – emerald). The export's vivid
  // accent green lives at the "on-tertiary-container" token (#00c071) and is
  // used directly throughout the reference screens (stars, checkmarks,
  // trend arrows), so it's mapped to both tertiary and onTertiaryContainer
  // here to match usage 1:1.
  static const Color tertiary = Color(0xFF2C687B);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF1E4E5E);
  static const Color onTertiaryContainer = Color(0xFF8CC7C4);

  /// Accessible green for *text/labels on light fills* — the vivid [tertiary]
  /// (#00C071) fails WCAG AA as small text on near-white, so a darker emerald
  /// is used wherever green reads as words (mirrors AdminColors.tertiaryText).
  static const Color tertiaryText = Color(0xFF2C687B);
  static const Color tertiaryFixed = Color(0xFFC7E7E4);
  static const Color tertiaryFixedDim = Color(0xFF8CC7C4);
  static const Color onTertiaryFixed = Color(0xFF07222A);
  static const Color onTertiaryFixedVariant = Color(0xFF1E4E5E);

  // Rating / attention gold — the warm accent used for star ratings and the
  // "score" progress on the Business Quality Score card. Not part of the
  // teal/emerald core, but a deliberate, single source for the gold glyphs
  // that were previously hardcoded per-widget.
  static const Color ratingGold = Color(0xFF8CC7C4);

  // Error
  static const Color error = Color(0xFFDB1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Surfaces
  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF171C1C);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFD3DEDE);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F6F6);
  static const Color surfaceContainer = Color(0xFFE9F0F0);
  static const Color surfaceContainerHigh = Color(0xFFE1EAEA);
  static const Color surfaceContainerHighest = Color(0xFFD9E4E4);
  static const Color onSurface = Color(0xFF171C1C);
  static const Color onSurfaceVariant = Color(0xFF3F4949);
  static const Color surfaceVariant = Color(0xFFD9E4E4);
  static const Color inverseSurface = Color(0xFF2A3131);
  static const Color inverseOnSurface = Color(0xFFF1F6F6);

  // Outline
  static const Color outline = Color(0xFF6F7B7B);
  static const Color outlineVariant = Color(0xFFC6D2D2);

  // Social auth brand colors (not part of the design system; kept for the
  // OAuth buttons which mirror each provider's real brand mark)
  static const Color appleBlack = Color(0xFF191C1C);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);
}
