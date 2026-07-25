import 'package:flutter/material.dart';

/// The app's brightness-aware semantic palette.
///
/// Every colour that differs between light and dark lives here, resolved once
/// per theme and read from the widget tree via `context.palette`. This is what
/// makes the appearance toggle actually work: screens no longer hardcode the
/// light `AppColors.event*` constants, they ask the palette for the semantic
/// role ("card background", "muted foreground") and get the right value for the
/// active brightness.
///
/// Brand-fixed colours that are identical in both themes (the teal primary, the
/// destructive red, the OAuth brand marks) stay as `const` in [AppColors] and
/// are referenced directly.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.eventPrimary,
    required this.eventPrimaryLight,
    required this.eventAccent,
    required this.eventBackground,
    required this.eventPageBackground,
    required this.eventMutedBackground,
    required this.eventMutedForeground,
    required this.eventDarkIcon,
    required this.eventSoftText,
    required this.eventBorder,
    required this.eventShadow,
    required this.eventBlack,
    required this.eventSelectedBackground,
    required this.eventLightBlue,
    required this.eventMapGreen,
    required this.onPrimary,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textMuted,
    required this.border,
    required this.ratingGold,
  });

  // Customer ("Hafla") semantic roles — names mirror the old
  // AppColors.event* tokens so the migration is a clean rename.
  final Color eventPrimary;
  final Color eventPrimaryLight;
  final Color eventAccent;
  final Color eventBackground;
  final Color eventPageBackground;
  final Color eventMutedBackground;
  final Color eventMutedForeground;
  final Color eventDarkIcon;
  final Color eventSoftText;
  final Color eventBorder;
  final Color eventShadow;
  final Color eventBlack;
  final Color eventSelectedBackground;
  final Color eventLightBlue;
  final Color eventMapGreen;

  // Shared roles used by vendor & admin surfaces too.
  final Color onPrimary;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textMuted;
  final Color border;
  final Color ratingGold;

  /// Light theme values — teal brand on a cool near-white surface ramp.
  static const AppPalette light = AppPalette(
    eventPrimary: Color(0xFF296678),
    eventPrimaryLight: Color(0xFF34788C),
    eventAccent: Color(0xFF296678),
    eventBackground: Color(0xFFFFFFFF),
    eventPageBackground: Color(0xFFF3FBFE),
    eventMutedBackground: Color(0xFFE8EFF2),
    eventMutedForeground: Color(0xFF4C5F66),
    eventDarkIcon: Color(0xFF171C1F),
    eventSoftText: Color(0xFFB9E4F2),
    eventBorder: Color(0xFFDCE4E7),
    eventShadow: Color(0x14296678),
    eventBlack: Color(0xFF171C1F),
    eventSelectedBackground: Color(0xFFDBF1FB),
    eventLightBlue: Color(0xFFE4F4FA),
    eventMapGreen: Color(0xFFE4F4F4),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFE8EFF2),
    textPrimary: Color(0xFF171C1F),
    textMuted: Color(0xFF4C5F66),
    border: Color(0xFFDCE4E7),
    // Spec tertiary gold: 6.46:1 on white, 6.16:1 on the page ramp. The old
    // #E0A32E (2.22:1) failed the 3:1 non-text floor for star icons.
    ratingGold: Color(0xFF7E5704),
  );

  /// Dark theme values — cool near-black surfaces from the token ramp.
  /// [eventPrimary] is a mid-teal that sits behind white text (hero, fills);
  /// [eventAccent] is the bright cyan used for accent text/links on the dark
  /// surfaces.
  static const AppPalette dark = AppPalette(
    // Tone-80 teal: a color on a dark surface must move up to tone ~80 to clear
    // AA. The old #2C7C93 (tone ~48) failed as text/link (3.45:1) and its
    // selected chip fell below the 3:1 non-text floor (2.53:1).
    eventPrimary: Color(0xFF96CFE4),
    eventPrimaryLight: Color(0xFF22697E),
    eventAccent: Color(0xFF96CFE4),
    eventBackground: Color(0xFF1B2023),
    eventPageBackground: Color(0xFF0E1417),
    eventMutedBackground: Color(0xFF252B2D),
    eventMutedForeground: Color(0xFFB4CAD3),
    eventDarkIcon: Color(0xFFDCE4E7),
    eventSoftText: Color(0xFFB5EBFF),
    eventBorder: Color(0xFF2B3134),
    eventShadow: Color(0x40000000),
    eventBlack: Color(0xFFDCE4E7),
    eventSelectedBackground: Color(0xFF034E60),
    eventLightBlue: Color(0xFF16242A),
    eventMapGreen: Color(0xFF16242A),
    // Dark onPrimary must be dark ink now that eventPrimary is a light tone-80
    // teal — dark text on the light fill instead of white on a mid teal.
    onPrimary: Color(0xFF003543),
    surface: Color(0xFF1B2023),
    surfaceMuted: Color(0xFF252B2D),
    textPrimary: Color(0xFFDCE4E7),
    textMuted: Color(0xFFB4CAD3),
    border: Color(0xFF2B3134),
    ratingGold: Color(0xFFF2BD6E),
  );

  @override
  AppPalette copyWith({
    Color? eventPrimary,
    Color? eventPrimaryLight,
    Color? eventAccent,
    Color? eventBackground,
    Color? eventPageBackground,
    Color? eventMutedBackground,
    Color? eventMutedForeground,
    Color? eventDarkIcon,
    Color? eventSoftText,
    Color? eventBorder,
    Color? eventShadow,
    Color? eventBlack,
    Color? eventSelectedBackground,
    Color? eventLightBlue,
    Color? eventMapGreen,
    Color? onPrimary,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textMuted,
    Color? border,
    Color? ratingGold,
  }) {
    return AppPalette(
      eventPrimary: eventPrimary ?? this.eventPrimary,
      eventPrimaryLight: eventPrimaryLight ?? this.eventPrimaryLight,
      eventAccent: eventAccent ?? this.eventAccent,
      eventBackground: eventBackground ?? this.eventBackground,
      eventPageBackground: eventPageBackground ?? this.eventPageBackground,
      eventMutedBackground: eventMutedBackground ?? this.eventMutedBackground,
      eventMutedForeground: eventMutedForeground ?? this.eventMutedForeground,
      eventDarkIcon: eventDarkIcon ?? this.eventDarkIcon,
      eventSoftText: eventSoftText ?? this.eventSoftText,
      eventBorder: eventBorder ?? this.eventBorder,
      eventShadow: eventShadow ?? this.eventShadow,
      eventBlack: eventBlack ?? this.eventBlack,
      eventSelectedBackground:
          eventSelectedBackground ?? this.eventSelectedBackground,
      eventLightBlue: eventLightBlue ?? this.eventLightBlue,
      eventMapGreen: eventMapGreen ?? this.eventMapGreen,
      onPrimary: onPrimary ?? this.onPrimary,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      ratingGold: ratingGold ?? this.ratingGold,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      eventPrimary: Color.lerp(eventPrimary, other.eventPrimary, t)!,
      eventPrimaryLight:
          Color.lerp(eventPrimaryLight, other.eventPrimaryLight, t)!,
      eventAccent: Color.lerp(eventAccent, other.eventAccent, t)!,
      eventBackground: Color.lerp(eventBackground, other.eventBackground, t)!,
      eventPageBackground:
          Color.lerp(eventPageBackground, other.eventPageBackground, t)!,
      eventMutedBackground:
          Color.lerp(eventMutedBackground, other.eventMutedBackground, t)!,
      eventMutedForeground:
          Color.lerp(eventMutedForeground, other.eventMutedForeground, t)!,
      eventDarkIcon: Color.lerp(eventDarkIcon, other.eventDarkIcon, t)!,
      eventSoftText: Color.lerp(eventSoftText, other.eventSoftText, t)!,
      eventBorder: Color.lerp(eventBorder, other.eventBorder, t)!,
      eventShadow: Color.lerp(eventShadow, other.eventShadow, t)!,
      eventBlack: Color.lerp(eventBlack, other.eventBlack, t)!,
      eventSelectedBackground: Color.lerp(
          eventSelectedBackground, other.eventSelectedBackground, t)!,
      eventLightBlue: Color.lerp(eventLightBlue, other.eventLightBlue, t)!,
      eventMapGreen: Color.lerp(eventMapGreen, other.eventMapGreen, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      ratingGold: Color.lerp(ratingGold, other.ratingGold, t)!,
    );
  }
}

/// `context.palette` — the brightness-correct semantic colours for the current
/// theme. Falls back to the light palette if the extension is somehow missing,
/// so a screen can never crash for lack of a colour.
extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
