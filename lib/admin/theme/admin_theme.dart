// CupertinoPageTransitionsBuilder is exported by cupertino.dart, not
// material.dart, so the iOS-style page transitions below need this import.
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_colors.dart';
import 'admin_text_styles.dart';

/// Shape tokens: 8px buttons/inputs, 16px cards/modals, 24px max large
/// containers, full-pill chips.
class AdminRadius {
  AdminRadius._();
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double full = 999;
}

/// Spacing tokens: 8px base unit, 16px gutters, 24px outer margin.
class AdminSpacing {
  AdminSpacing._();
  static const double unit = 8;
  static const double gutter = 16;
  static const double margin = 24;
}

/// Width above which the sidebar is permanently docked; below it, the admin
/// shell collapses to a top bar + drawer.
const double kAdminSidebarBreakpoint = 1024;

class AdminTheme {
  AdminTheme._();

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AdminColors.primary,
    onPrimary: AdminColors.onPrimary,
    primaryContainer: AdminColors.primaryContainer,
    onPrimaryContainer: AdminColors.onPrimaryContainer,
    secondary: AdminColors.secondary,
    onSecondary: AdminColors.onSecondary,
    secondaryContainer: AdminColors.secondaryContainer,
    onSecondaryContainer: AdminColors.onSecondaryContainer,
    tertiary: AdminColors.tertiary,
    onTertiary: AdminColors.onTertiary,
    tertiaryContainer: AdminColors.tertiaryContainer,
    onTertiaryContainer: AdminColors.onTertiaryContainer,
    error: AdminColors.error,
    onError: AdminColors.onError,
    errorContainer: AdminColors.errorContainer,
    onErrorContainer: AdminColors.onErrorContainer,
    surface: AdminColors.surface,
    onSurface: AdminColors.onSurface,
    surfaceContainerLowest: AdminColors.surfaceContainerLowest,
    surfaceContainerLow: AdminColors.surfaceContainerLow,
    surfaceContainerHigh: AdminColors.surfaceContainerHigh,
    onSurfaceVariant: AdminColors.onSurfaceVariant,
    outline: AdminColors.outline,
    outlineVariant: AdminColors.outlineVariant,
  );

  static final ColorScheme _darkScheme = const ColorScheme.dark().copyWith(
    // Cool near-black surfaces with the teal / pink / gold accents.
    primary: const Color(0xFF96CFE4),
    onPrimary: const Color(0xFF003543),
    primaryContainer: const Color(0xFF034E60),
    onPrimaryContainer: const Color(0xFFB5EBFF),
    secondary: const Color(0xFFFFADE1),
    onSecondary: const Color(0xFF5D0947),
    secondaryContainer: const Color(0xFF78275F),
    onSecondaryContainer: const Color(0xFFFFD7EF),
    tertiary: const Color(0xFFF2BD6E),
    onTertiary: const Color(0xFF432C00),
    tertiaryContainer: const Color(0xFF604100),
    onTertiaryContainer: const Color(0xFFFFDDB2),
    error: const Color(0xFFFFB4AB),
    onError: const Color(0xFF68000F),
    errorContainer: const Color(0xFF93001A),
    onErrorContainer: const Color(0xFFFFDAD6),
    surface: const Color(0xFF0E1417),
    onSurface: const Color(0xFFDCE4E7),
    surfaceContainerLowest: const Color(0xFF070F12),
    surfaceContainerLow: const Color(0xFF171C1F),
    surfaceContainer: const Color(0xFF1B2023),
    surfaceContainerHigh: const Color(0xFF252B2D),
    surfaceContainerHighest: const Color(0xFF303638),
    onSurfaceVariant: const Color(0xFFB4CAD3),
    outline: const Color(0xFF7F949D),
    outlineVariant: const Color(0xFF364A51),
  );

  /// Light theme — the admin panel's original "Corporate Modern" look.
  static ThemeData get theme => _build(_lightScheme);

  /// Dark counterpart, so the admin panel respects the appearance toggle.
  static ThemeData get dark => _build(_darkScheme);

  /// Builds the admin [ThemeData] from a [ColorScheme] so light and dark share
  /// one definition and component colours always track the active brightness.
  static ThemeData _build(ColorScheme cs) {
    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.surface,
      fontFamily: GoogleFonts.inter().fontFamily,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AdminTextStyles.headlineMd(color: cs.onSurface),
        iconTheme: IconThemeData(color: cs.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
          side: BorderSide(color: cs.outlineVariant),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminRadius.md)),
          textStyle: AdminTextStyles.labelMd(color: cs.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminRadius.md)),
          textStyle: AdminTextStyles.labelMd(color: cs.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: AdminTextStyles.bodyMd(color: cs.outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminRadius.sm)),
        iconColor: cs.primary,
        titleTextStyle: AdminTextStyles.labelMd(color: cs.onSurface),
        subtitleTextStyle: AdminTextStyles.bodyMd(color: cs.onSurfaceVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AdminTextStyles.headlineMd(color: cs.onSurface),
        contentTextStyle: AdminTextStyles.bodyMd(color: cs.onSurfaceVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminRadius.md)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cs.onSurface,
        contentTextStyle: AdminTextStyles.bodyMd(color: cs.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminRadius.sm)),
      ),
    );
  }
}
