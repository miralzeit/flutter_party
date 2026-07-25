import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModePreferenceKey = 'eventflow.themeMode';

/// App-wide light/dark/system appearance. Persists to [SharedPreferences] the
/// same way locale and currency do, so the choice survives a cold start (it
/// used to reset to light every launch). The Appearance setting in the profile
/// screens calls [AppThemeModeNotifier.setThemeMode] and the [MaterialApp]
/// rebuilds.
final appThemeModeProvider =
    StateNotifierProvider<AppThemeModeNotifier, ThemeMode>((ref) {
  return AppThemeModeNotifier()..loadSaved();
});

class AppThemeModeNotifier extends StateNotifier<ThemeMode> {
  // Defaults to light: that's what a fresh install / a device with no saved
  // preference shows, rather than following the OS setting.
  AppThemeModeNotifier() : super(ThemeMode.light);

  Future<void> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeModePreferenceKey);
    state = _decode(saved);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModePreferenceKey, mode.name);
  }

  static ThemeMode _decode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }
}
