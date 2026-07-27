import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/user_tab_provider.dart';

/// The single bottom navigation bar for the customer app.
///
/// Built once by the shell and kept alive across tab switches — selecting a tab
/// only moves [userTabProvider], so the bar itself never rebuilds behind a page
/// transition.
class UserBottomNav extends ConsumerWidget {
  const UserBottomNav({super.key});

  static const List<_NavDestination> _destinations = [
    _NavDestination(UserTab.home, 'nav.home', Icons.home_rounded),
    _NavDestination(UserTab.chat, 'nav.chat', Icons.chat_bubble_rounded),
    _NavDestination(
      UserTab.checklist,
      'nav.checklist',
      Icons.fact_check_rounded,
    ),
    _NavDestination(UserTab.profile, 'nav.profile', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(userTabProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      decoration: BoxDecoration(
        color: context.palette.eventBackground,
        border: Border(top: BorderSide(color: context.palette.eventBorder)),
        boxShadow: [
          BoxShadow(
            color: context.palette.eventShadow,
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _destinations.map((destination) {
            return _UserBottomNavItem(
              destination: destination,
              active: destination.tab == current,
              onTap: () =>
                  ref.read(userTabProvider.notifier).state = destination.tab,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination(this.tab, this.label, this.icon);

  final UserTab tab;
  final String label;
  final IconData icon;
}

class _UserBottomNavItem extends StatelessWidget {
  const _UserBottomNavItem({
    required this.destination,
    required this.active,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemColor = active
        ? context.palette.eventPrimary
        : context.palette.eventMutedForeground;
    final iconColor = active
        ? AppColors.onPrimary
        : context.palette.eventMutedForeground;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 78,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: active ? 48 : 40,
              height: 32,
              decoration: BoxDecoration(
                color: active
                    ? context.palette.eventPrimary
                    : context.palette.eventBackground,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Icon(destination.icon, color: iconColor, size: 23),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(destination.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm(color: itemColor).copyWith(
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
