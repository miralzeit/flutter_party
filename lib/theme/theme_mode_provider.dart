import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App-wide light/dark/system appearance. Defaults to light; the Appearance
/// setting in the profile screens updates it and the [MaterialApp] rebuilds.
final appThemeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
