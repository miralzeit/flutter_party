import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

/// Shown right after the onboarding walkthrough: asks the new customer whether
/// they already have an event coming up.
///
/// * "Yes" drops them straight into the event-details form on top of Home, so
///   finishing (or backing out of) the form lands them on Home with the event
///   created.
/// * "Not yet" skips to Home; they can always add an event later.
class EventPromptScreen extends StatelessWidget {
  const EventPromptScreen({super.key});

  void _yes(BuildContext context) {
    final navigator = Navigator.of(context);
    // Put Home underneath, then open the event form on top of it, so the form
    // pops back to Home rather than to this prompt.
    navigator.pushReplacementNamed('/home');
    navigator.pushNamed('/plan-event');
  }

  void _skip(BuildContext context) =>
      Navigator.of(context).pushReplacementNamed('/home');

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.primary;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.eventLightBlue, AppColors.background],
            stops: [0.0, 0.5],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, Color(0xFF17505F)],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.celebration_rounded, color: Colors.white, size: 46),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Do you have an event coming soon?',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineLg(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Tell us a few details and we'll help you plan it from day one — or skip for now and add one whenever you're ready.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant).copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 34),
                    ElevatedButton(
                      onPressed: () => _yes(context),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_available_rounded, size: 20),
                          SizedBox(width: 8),
                          Text('Yes, I have an event'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => _skip(context),
                      child: const Text('Not yet, skip for now'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
