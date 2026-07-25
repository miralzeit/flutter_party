// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../user/l10n/app_localizations.dart';
import '../../theme/app_text_styles.dart';

/// The languages the app actually supports, shown with their native names.
/// Kept in step with `AppLocalizations.supportedLocales` (English + Arabic);
/// Hebrew used to be listed here but was never backed by translations.
const List<(String, String)> _languages = [
  ('en', 'English'),
  ('ar', 'العربية'),
];

/// "Language" drill-in — picks a language and pops the chosen language code
/// back to Settings, which applies it through the app-wide locale provider
/// (switching the whole app, RTL included).
class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key, required this.current});

  /// The language code of the active locale (e.g. `en`, `ar`).
  final String current;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('vendor.language'))),
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: RadioGroup<String>(
              groupValue: current,
              onChanged: (value) => Navigator.of(context).pop(value),
              child: ListView(
                children: [
                  for (final (code, label) in _languages)
                    RadioListTile<String>(
                      title: Text(label, style: AppTextStyles.labelMd()),
                      value: code,
                      activeColor: cs.primary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
