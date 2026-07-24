import 'package:flutter/material.dart';

/// Vendor-module palette — the same Material 3 brand as the customer
/// [lib/theme/app_colors.dart] and admin [AdminColors]: a teal primary
/// (#296678), pink secondary (#924178) and gold tertiary (#7E5704) on a cool
/// near-white surface ramp, red reserved for destructive actions.
///
/// Brightness-dependent roles resolve through the theme [ColorScheme] (vendor
/// screens read `Theme.of(context).colorScheme`); this class holds the static,
/// brightness-independent brand tokens. Keep the values in sync with the other
/// two modules.
class AppColors {
  AppColors._();

  // Brand / primary — teal.
  static const Color primary = Color(0xFF296678);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFB5EBFF);
  static const Color onPrimaryContainer = Color(0xFF001F28);
  static const Color primaryFixed = Color(0xFFB5EBFF);
  static const Color primaryFixedDim = Color(0xFF96CFE4);
  static const Color onPrimaryFixed = Color(0xFF001F28);
  static const Color onPrimaryFixedVariant = Color(0xFF034E60);
  static const Color inversePrimary = Color(0xFF96CFE4);
  static const Color surfaceTint = Color(0xFF296678);

  // Secondary — pink.
  static const Color secondary = Color(0xFF924178);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFD7EF);
  static const Color onSecondaryContainer = Color(0xFF3C002C);
  static const Color secondaryFixed = Color(0xFFFFD7EF);
  static const Color secondaryFixedDim = Color(0xFFFFADE1);
  static const Color onSecondaryFixed = Color(0xFF3C002C);
  static const Color onSecondaryFixedVariant = Color(0xFF78275F);

  // Tertiary — gold.
  static const Color tertiary = Color(0xFF7E5704);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFFDDB2);
  static const Color onTertiaryContainer = Color(0xFF261900);

  /// Gold used wherever a positive/attention status reads as words on a light
  /// fill, kept accessible against near-white.
  static const Color tertiaryText = Color(0xFF7E5704);
  static const Color tertiaryFixed = Color(0xFFFFDDB2);
  static const Color tertiaryFixedDim = Color(0xFFF2BD6E);
  static const Color onTertiaryFixed = Color(0xFF261900);
  static const Color onTertiaryFixedVariant = Color(0xFF604100);

  // Rating / attention gold — star ratings and the Quality Score progress.
  static const Color ratingGold = Color(0xFFE0A32E);

  // Error
  static const Color error = Color(0xFFBA1829);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF3E0400);

  // Surfaces
  static const Color background = Color(0xFFF3FBFE);
  static const Color onBackground = Color(0xFF171C1F);
  static const Color surface = Color(0xFFF3FBFE);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFDCE4E7);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEDF5F8);
  static const Color surfaceContainer = Color(0xFFE8EFF2);
  static const Color surfaceContainerHigh = Color(0xFFE2E9EC);
  static const Color surfaceContainerHighest = Color(0xFFDCE4E7);
  static const Color onSurface = Color(0xFF171C1F);
  static const Color onSurfaceVariant = Color(0xFF364A51);
  static const Color surfaceVariant = Color(0xFFDCE4E7);
  static const Color inverseSurface = Color(0xFF2C3134);
  static const Color inverseOnSurface = Color(0xFFEAF2F5);

  // Outline
  static const Color outline = Color(0xFF596E76);
  static const Color outlineVariant = Color(0xFFB4CAD3);

  // Social auth brand colors
  static const Color appleBlack = Color(0xFF191C1C);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);
}
