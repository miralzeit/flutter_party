import 'package:flutter/material.dart';

/// Admin Panel palette — matches the customer/vendor Material 3 brand exactly
/// (teal primary, pink secondary, gold tertiary) so both halves of the product
/// read as one system. These are the LIGHT values; the dark scheme lives in
/// [AdminTheme]. Kept as its own token set rather than a direct import so the
/// modules stay independently buildable.
class AdminColors {
  AdminColors._();

  static const Color primary = Color(0xFF296678);
  static const Color primaryContainer = Color(0xFFB5EBFF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF001F28);

  // Secondary — pink.
  static const Color secondary = Color(0xFF924178);
  static const Color secondaryContainer = Color(0xFFFFD7EF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF3C002C);

  // Tertiary — gold.
  static const Color tertiary = Color(0xFF7E5704);
  static const Color tertiaryContainer = Color(0xFFFFDDB2);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onTertiaryContainer = Color(0xFF261900);

  /// Accent text on light fills — gold, readable as words.
  static const Color tertiaryText = Color(0xFF7E5704);

  static const Color error = Color(0xFFBA1829);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF3E0400);

  /// Warning accent — for "ACTION REQ" / pending-review states, distinct from
  /// both tertiary (accent) and error (destructive).
  static const Color warning = Color(0xFF835500);
  static const Color warningContainer = Color(0xFFFFDDB7);

  /// Brightness-aware [warning]. The deep amber reads on light surfaces but is
  /// far too dark on the near-black dark scaffold, so it lifts to a tone-80
  /// amber there. Unlike the primary/tertiary/error accents there is no
  /// [ColorScheme] slot for "warning", so callers resolve it through this.
  static Color warningFor(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFFFFB865) : warning;

  static const Color background = Color(0xFFF3FBFE);
  static const Color surface = Color(0xFFF3FBFE);
  static const Color surfaceContainerLow = Color(0xFFEDF5F8);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFE2E9EC);

  static const Color outline = Color(0xFF596E76);
  static const Color outlineVariant = Color(0xFFB4CAD3);

  static const Color onSurface = Color(0xFF171C1F);
  static const Color onSurfaceVariant = Color(0xFF364A51);
}
