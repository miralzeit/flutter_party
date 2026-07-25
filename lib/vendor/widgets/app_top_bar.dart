import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

/// Shared "Hafla" branded top bar used across the auth screens.
/// Mirrors the sticky header in the Stitch exports: logo icon + wordmark.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surface,
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.event_available, color: cs.primary, size: 28),
          const SizedBox(width: 8),
          Text('Hafla', style: AppTextStyles.headlineLgMobile(color: cs.primary)),
        ],
      ),
    );
  }
}
