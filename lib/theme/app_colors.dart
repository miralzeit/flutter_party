import 'package:flutter/material.dart';

/// Shared app palette — a deep teal brand (#2C687B) with a soft aqua accent
/// (#8CC7C4), on a clean white background, with red (#DB1A1A) reserved for
/// errors/destructive actions. Kept in sync with lib/vendor/theme and
/// lib/admin/theme so the whole product reads as one system.
class AppColors {
  AppColors._();

  // Brand / primary — deep teal.
  static const Color primary = Color(0xFF2C687B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF24586B);
  static const Color onPrimaryContainer = Color(0xFF8CC7C4);
  static const Color primaryFixedDim = Color(0xFF8CC7C4);
  static const Color surfaceTint = Color(0xFF2C687B);

  // Secondary / accent — soft aqua.
  static const Color secondary = Color(0xFF35707F);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFC8E7E4);
  static const Color onSecondaryContainer = Color(0xFF14424D);

  // Tertiary (positive / accent) — deep teal for visibility, aqua on dark.
  static const Color tertiary = Color(0xFF2C687B);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF1E4E5E);
  static const Color onTertiaryContainer = Color(0xFF8CC7C4);

  // Error — red, distinct from the teal brand.
  static const Color error = Color(0xFFDB1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Surfaces — white with cool light-teal tints.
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

  // Outline
  static const Color outline = Color(0xFF6F7B7B);
  static const Color outlineVariant = Color(0xFFC6D2D2);

  // Social auth brand colors
  static const Color appleBlack = Color(0xFF181C22);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);

  // EventFlow (customer) screens. Deep teal brand, aqua tints, white surfaces.
  static const Color eventPrimary = Color(0xFF2C687B);
  static const Color eventPrimaryLight = Color(0xFF35798E);
  static const Color eventAccent = Color(0xFF2C687B);
  static const Color eventBackground = Color(0xFFFFFFFF);
  static const Color eventMutedBackground = Color(0xFFF1F6F6);
  static const Color eventMutedForeground = Color(0xFF667070);
  static const Color eventDarkIcon = Color(0xFF313735);
  static const Color eventSoftText = Color(0xFFB7DEDB);
  static const Color eventBorder = Color(0xFFE2ECEC);
  static const Color eventShadow = Color(0x142C687B);
  static const Color eventBlack = Color(0xFF141818);
  static const Color eventPageBackground = Color(0xFFFFFFFF);
  static const Color eventSelectedBackground = Color(0xFFE1F0EF);
  static const Color eventLightBlue = Color(0xFFE4F2F1);
  static const Color eventMapGreen = Color(0xFFDDEEEC);
}
