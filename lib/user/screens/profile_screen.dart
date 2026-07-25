import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/checklist_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/event_provider.dart';
import '../providers/user_profile_provider.dart';
import '../services/user_profile_api_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../legal/legal_document_screen.dart';
import '../../legal/legal_documents.dart';
import '../../theme/theme_mode_provider.dart';
import '../../screens/login_register_screen.dart';
import 'chat_screen.dart';
import 'checklist_screen.dart';
import 'edit_profile_screen.dart';
import 'event_flow_home_screen.dart';
import 'help_center_screen.dart';
import 'notification_settings_screen.dart';
import 'security_settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEvent = ref.watch(activeEventProvider);
    final profile = ref.watch(userProfileProvider);
    final tasks = ref.watch(checklistTasksProvider);
    final pendingTasks = tasks.where((task) => !task.isCompleted).length;

    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      body: SafeArea(
        child: Column(
          children: [
            const _ProfileHeader(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      _ProfileTopCard(profile: profile),
                      const _SectionLabel('Account'),
                      _SettingsCard(
                        rows: [
                          _SettingsRowData(
                            icon: Icons.person_outline_rounded,
                            title: context.tr('profile.edit_profile'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                            ),
                          ),
                          _SettingsRowData(
                            icon: Icons.notifications_none_rounded,
                            title: context.tr('profile.notifications'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                            ),
                          ),
                          _SettingsRowData(
                            icon: Icons.lock_outline_rounded,
                            title: context.tr('profile.security_password'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const SecuritySettingsScreen()),
                            ),
                          ),
                        ],
                      ),
                      const _SectionLabel('Preferences'),
                      _PreferencesCard(),
                      if (activeEvent != null) ...[
                        const _SectionLabel('My event'),
                        _SettingsCard(
                          rows: [
                            _SettingsRowData(
                              icon: Icons.event_outlined,
                              title: activeEvent.eventName,
                              subtitle: '$pendingTasks tasks left · ${activeEvent.location}',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChecklistScreen(eventName: activeEvent.eventName),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const _SectionLabel('Support'),
                      const _SupportCard(),
                      const SizedBox(height: 24),
                      const _LogoutButton(),
                      const SizedBox(height: 16),
                      const _FooterText(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _ProfileBottomNav(),
    );
  }
}

/// The tappable identity row at the top — avatar, name, email → Edit Profile.
class _ProfileTopCard extends StatelessWidget {
  const _ProfileTopCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const _UserAvatar(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.email,
                      style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground)
                          .copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: context.palette.eventBackground,
        border: Border(bottom: BorderSide(color: context.palette.eventBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr('nav.profile'),
              style: AppTextStyles.headlineMd(
                color: context.palette.eventBlack,
              ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed('/notifications'),
            icon: const Icon(Icons.notifications_none_rounded),
            color: context.palette.eventDarkIcon,
          ),
          const SizedBox(width: 4),
          const _UserAvatar(size: 38),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    // Minimal / iOS-style grouped header: small, muted, uppercase, with the
    // section's top spacing built in.
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 26, 10, 8),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground).copyWith(letterSpacing: 0.5),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.rows});

  final List<_SettingsRowData> rows;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            _SettingsRow(data: rows[index]),
            if (index != rows.length - 1)
              Divider(height: 1, thickness: 1, indent: 52, color: context.palette.eventBorder),
          ],
        ],
      ),
    );
  }
}

class _SettingsRowData {
  const _SettingsRowData({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.data});

  final _SettingsRowData data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(data.icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                        .copyWith(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0),
                  ),
                  if (data.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      data.subtitle!,
                      style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground)
                          .copyWith(fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            if (data.trailing != null)
              data.trailing!
            else if (data.showChevron)
              const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}

class _PreferencesCard extends ConsumerWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final languageLabel = locale.languageCode == 'ar'
        ? context.tr('profile.arabic')
        : context.tr('profile.english');
    final currencyCode = ref.watch(currencyProvider);
    final appearanceLabel = switch (ref.watch(appThemeModeProvider)) {
      ThemeMode.dark => 'Dark',
      ThemeMode.light => 'Light',
      ThemeMode.system => 'System',
    };

    return _WhiteCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingsRow(
            data: _SettingsRowData(
              icon: Icons.language_rounded,
              title: context.tr('profile.language'),
              trailing: _PreferenceTrailing(label: languageLabel),
              showChevron: false,
              onTap: () => _showLanguageSelector(context, ref),
            ),
          ),
          Divider(height: 1, thickness: 1, indent: 52, color: context.palette.eventBorder),
          _SettingsRow(
            data: _SettingsRowData(
              icon: Icons.credit_card_rounded,
              title: context.tr('profile.currency'),
              trailing: _PreferenceTrailing(label: currencyCode),
              showChevron: false,
              onTap: () => _showCurrencySelector(context, ref),
            ),
          ),
          Divider(height: 1, thickness: 1, indent: 52, color: context.palette.eventBorder),
          _SettingsRow(
            data: _SettingsRowData(
              icon: Icons.brightness_6_rounded,
              title: 'Appearance',
              trailing: _PreferenceTrailing(label: appearanceLabel),
              showChevron: false,
              onTap: () => _showAppearanceSelector(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppearanceSelector(BuildContext context, WidgetRef ref) {
    final current = ref.read(appThemeModeProvider);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in const [
                (ThemeMode.light, 'Light'),
                (ThemeMode.dark, 'Dark'),
                (ThemeMode.system, 'System'),
              ]) ...[
                _PreferenceOption(
                  label: option.$2,
                  selected: current == option.$1,
                  onTap: () {
                    ref.read(appThemeModeProvider.notifier).setThemeMode(option.$1);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                if (option.$1 != ThemeMode.system) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.read(appLocaleProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.eventBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PreferenceOption(
                  label: context.tr('profile.english'),
                  selected: currentLocale.languageCode == 'en',
                  onTap: () =>
                      _selectLanguage(context, ref, const Locale('en')),
                ),
                const SizedBox(height: 10),
                _PreferenceOption(
                  label: context.tr('profile.arabic'),
                  selected: currentLocale.languageCode == 'ar',
                  onTap: () =>
                      _selectLanguage(context, ref, const Locale('ar')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCurrencySelector(BuildContext context, WidgetRef ref) {
    final currentCurrency = ref.read(currencyProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.eventBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final currencyCode in supportedCurrencyCodes) ...[
                  _PreferenceOption(
                    label: currencyCode,
                    selected: currentCurrency == currencyCode,
                    onTap: () => _selectCurrency(context, ref, currencyCode),
                  ),
                  if (currencyCode != supportedCurrencyCodes.last)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectCurrency(
    BuildContext context,
    WidgetRef ref,
    String currencyCode,
  ) async {
    try {
      await ref.read(currencyProvider.notifier).setCurrency(currencyCode);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _selectLanguage(
    BuildContext context,
    WidgetRef ref,
    Locale locale,
  ) async {
    await ref.read(appLocaleProvider.notifier).setLocale(locale);
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _PreferenceOption extends StatelessWidget {
  const _PreferenceOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? context.palette.eventSelectedBackground
              : context.palette.eventMutedBackground,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? context.palette.eventPrimary : context.palette.eventBorder,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelMd(
                  color: context.palette.eventBlack,
                ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                color: context.palette.eventPrimary,
              ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceTrailing extends StatelessWidget {
  const _PreferenceTrailing({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.labelMd(
            color: context.palette.eventMutedForeground,
          ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right_rounded,
          color: context.palette.eventMutedForeground,
        ),
      ],
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  void _openDocument(BuildContext context, LegalDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LegalDocumentScreen(document: document)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      rows: [
        _SettingsRowData(
          icon: Icons.help_outline_rounded,
          title: context.tr('profile.help_center'),
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const HelpCenterScreen()));
          },
        ),
        _SettingsRowData(
          icon: Icons.description_rounded,
          title: context.tr('profile.terms'),
          onTap: () => _openDocument(context, termsOfService),
        ),
        _SettingsRowData(
          icon: Icons.shield_outlined,
          title: context.tr('profile.privacy'),
          onTap: () => _openDocument(context, privacyPolicy),
        ),
        _SettingsRowData(
          icon: Icons.groups_outlined,
          title: 'Community Guidelines',
          onTap: () => _openDocument(context, communityGuidelines),
        ),
      ],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    // iOS-style: a centered destructive row inside a grouped card.
    return _WhiteCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginRegisterScreen()),
            (route) => false,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              context.tr('profile.logout'),
              style: AppTextStyles.labelMd(color: AppColors.error)
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          context.tr('profile.version'),
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSm(
            color: context.palette.eventMutedForeground,
          ).copyWith(letterSpacing: 0),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('profile.copyright'),
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSm(
            color: context.palette.eventMutedForeground,
          ).copyWith(fontSize: 10, letterSpacing: 0),
        ),
      ],
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceContainerHighest,
      ),
      child: Icon(
        Icons.person_rounded,
        color: AppColors.primary,
        size: size * 0.56,
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // Minimal / iOS grouped card: a clean white surface with a hairline
    // border on the light-gray page, rounded corners, no shadow.
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.palette.eventBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.eventBorder.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _ProfileBottomNav extends ConsumerWidget {
  const _ProfileBottomNav();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEvent = ref.watch(activeEventProvider);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
        decoration: BoxDecoration(
          color: context.palette.eventBackground,
          border: Border(top: BorderSide(color: context.palette.eventBorder)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _BottomNavItem(
              icon: Icons.home_rounded,
              label: context.tr('nav.home'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const EventFlowHomeScreen(),
                  ),
                );
              },
            ),
            _BottomNavItem(
              icon: Icons.chat_bubble_rounded,
              label: context.tr('nav.chat'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
            ),
            _BottomNavItem(
              icon: Icons.fact_check_rounded,
              label: context.tr('nav.checklist'),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => ChecklistScreen(
                      eventName: activeEvent?.eventName ?? 'Your Event',
                    ),
                  ),
                );
              },
            ),
            _BottomNavItem(
              icon: Icons.person_rounded,
              label: context.tr('nav.profile'),
              active: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? context.palette.eventPrimary
        : context.palette.eventMutedForeground;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active
                    ? context.palette.eventSelectedBackground
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm(color: color).copyWith(
                fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
