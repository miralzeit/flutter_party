import 'package:flutter/material.dart';

/// Shared app palette — a Material 3 scheme built on a teal primary (#296678),
/// a pink secondary (#924178) and a gold tertiary (#7E5704), with success,
/// warning and error roles. These are the LIGHT values; brightness-dependent
/// roles resolve through [AppPalette] (`context.palette`) and the app
/// [ColorScheme]. Kept in sync with lib/vendor/theme and lib/admin/theme so the
/// whole product reads as one system.
class AppColors {
  AppColors._();

  // Brand / primary — teal.
  static const Color primary = Color(0xFF296678);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFB5EBFF);
  static const Color onPrimaryContainer = Color(0xFF001F28);
  static const Color primaryFixedDim = Color(0xFF96CFE4);
  static const Color surfaceTint = Color(0xFF296678);

  // Secondary — pink.
  static const Color secondary = Color(0xFF924178);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFD7EF);
  static const Color onSecondaryContainer = Color(0xFF3C002C);

  // Tertiary — gold.
  static const Color tertiary = Color(0xFF7E5704);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFFDDB2);
  static const Color onTertiaryContainer = Color(0xFF261900);

  // Error — red, distinct from the brand.
  static const Color error = Color(0xFFBA1829);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF3E0400);

  // Success — green.
  static const Color success = Color(0xFF0C6D38);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFF9FF5B6);
  static const Color onSuccessContainer = Color(0xFF00210A);

  // Warning — amber.
  static const Color warning = Color(0xFF835500);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFDDB7);
  static const Color onWarningContainer = Color(0xFF271900);

  // Surfaces — cool near-white ramp.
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

  // Outline
  static const Color outline = Color(0xFF596E76);
  static const Color outlineVariant = Color(0xFFB4CAD3);

  // Inverse
  static const Color inverseSurface = Color(0xFF2C3134);
  static const Color onInverseSurface = Color(0xFFEAF2F5);
  static const Color inversePrimary = Color(0xFF96CFE4);

  // Rating / attention gold — the warm accent used for star ratings.
  static const Color ratingGold = Color(0xFFF2BD6E);

  // Social auth brand colors
  static const Color appleBlack = Color(0xFF181C22);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);

  // Hafla (customer) light fallbacks — mirror [AppPalette.light].
  static const Color eventPrimary = Color(0xFF296678);
  static const Color eventPrimaryLight = Color(0xFF34788C);
  static const Color eventAccent = Color(0xFF296678);
  static const Color eventBackground = Color(0xFFFFFFFF);
  static const Color eventMutedBackground = Color(0xFFE8EFF2);
  static const Color eventMutedForeground = Color(0xFF4C5F66);
  static const Color eventDarkIcon = Color(0xFF171C1F);
  static const Color eventSoftText = Color(0xFFB9E4F2);
  static const Color eventBorder = Color(0xFFDCE4E7);
  static const Color eventShadow = Color(0x14296678);
  static const Color eventBlack = Color(0xFF171C1F);
  static const Color eventPageBackground = Color(0xFFF3FBFE);
  static const Color eventSelectedBackground = Color(0xFFDBF1FB);
  static const Color eventLightBlue = Color(0xFFE4F4FA);
  static const Color eventMapGreen = Color(0xFFE4F4F4);
}
