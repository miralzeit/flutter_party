import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../legal/legal_document_screen.dart';
import '../../../legal/legal_documents.dart';
import '../../models/vendor.dart';
import '../../providers/business_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../../theme/theme_mode_provider.dart';
import '../login_register_screen.dart';
import '../set_up_profile_screen.dart';
import 'change_password_screen.dart';
import 'language_settings_screen.dart';
import 'manage_businesses_screen.dart';

/// Tab 4 — "Profile". Everything known about the vendor — the full personal
/// profile entered during onboarding, not just account-level controls — plus
/// businesses, app settings, security and account actions, as a grouped list.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;
  String _language = 'English';
  String _currency = 'ILS';

  static const _currencyOptions = ['ILS', 'USD', 'EUR', 'JOD'];

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Log Out')),
        ],
      ),
    );
    if (confirmed == true) _resetAndGoToLogin();
  }

  void _deleteAccount() async {
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account', style: TextStyle(color: Theme.of(context).colorScheme.error)),
        content: const Text(
          'This permanently deletes your account, all businesses, services and packages. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Continue', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (firstConfirm != true || !mounted) return;

    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Are you absolutely sure?', style: TextStyle(color: Theme.of(context).colorScheme.error)),
        content: const Text('Type nothing needed for this demo — confirming here deletes your account immediately.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete My Account', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (secondConfirm == true) _resetAndGoToLogin();
  }

  void _resetAndGoToLogin() {
    ref.read(vendorProvider.notifier).state = null;
    ref.read(businessesProvider.notifier).clear();
    ref.read(activeBusinessIdProvider.notifier).state = null;
    // Profile lives inside the shell's nested tab Navigator, so the reset must
    // target the ROOT navigator — otherwise login is pushed *inside* the shell
    // and the shell's bottom NavigationBar stays on screen, overlapping it.
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginRegisterScreen()),
      (route) => false,
    );
  }

  void _editProfile(Vendor? vendor) {
    if (vendor == null) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SetUpProfileScreen(initial: vendor)));
  }

  void _openLegal(LegalDocument document) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LegalDocumentScreen(document: document)));
  }

  String _appearanceLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.dark => 'Dark',
        ThemeMode.light => 'Light',
        ThemeMode.system => 'System',
      };

  void _pickCurrency() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in _currencyOptions)
              ListTile(
                title: Text(code, style: AppTextStyles.labelMd()),
                trailing: _currency == code ? Icon(Icons.check_rounded, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () {
                  setState(() => _currency = code);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _pickAppearance() {
    final current = ref.read(appThemeModeProvider);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in const [
              (ThemeMode.light, 'Light'),
              (ThemeMode.dark, 'Dark'),
              (ThemeMode.system, 'System'),
            ])
              ListTile(
                title: Text(option.$2, style: AppTextStyles.labelMd()),
                trailing: current == option.$1 ? Icon(Icons.check_rounded, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () {
                  ref.read(appThemeModeProvider.notifier).setThemeMode(option.$1);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final vendor = ref.watch(vendorProvider);
    final businesses = ref.watch(businessesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                _topCard(vendor),
                _label('Account'),
                _groupCard([
                  _navRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profile',
                    onTap: vendor == null ? null : () => _editProfile(vendor),
                  ),
                  _insetDivider,
                  _switchRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    value: _notificationsEnabled,
                    onChanged: (value) => setState(() => _notificationsEnabled = value),
                  ),
                  _insetDivider,
                  _navRow(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change Password',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
                    ),
                  ),
                ]),
                _label('Businesses'),
                _groupCard([
                  _navRow(
                    icon: Icons.storefront_outlined,
                    title: 'Manage Businesses',
                    subtitle: '${businesses.length} business${businesses.length == 1 ? '' : 'es'}',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ManageBusinessesScreen()),
                    ),
                  ),
                ]),
                _label('Preferences'),
                _groupCard([
                  _navRow(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    trailing: _valueTrailing(_language),
                    onTap: () async {
                      final selected = await Navigator.of(context).push<String>(
                        MaterialPageRoute(builder: (_) => LanguageSettingsScreen(current: _language)),
                      );
                      if (selected != null) setState(() => _language = selected);
                    },
                  ),
                  _insetDivider,
                  _navRow(
                    icon: Icons.credit_card_rounded,
                    title: 'Currency',
                    trailing: _valueTrailing(_currency),
                    onTap: _pickCurrency,
                  ),
                  _insetDivider,
                  _navRow(
                    icon: Icons.brightness_6_rounded,
                    title: 'Appearance',
                    trailing: _valueTrailing(_appearanceLabel(ref.watch(appThemeModeProvider))),
                    onTap: _pickAppearance,
                  ),
                ]),
                _label('Legal'),
                _groupCard([
                  _navRow(icon: Icons.description_outlined, title: 'Terms of Service', onTap: () => _openLegal(termsOfService)),
                  _insetDivider,
                  _navRow(icon: Icons.shield_outlined, title: 'Privacy Policy', onTap: () => _openLegal(privacyPolicy)),
                  _insetDivider,
                  _navRow(icon: Icons.groups_outlined, title: 'Community Guidelines', onTap: () => _openLegal(communityGuidelines)),
                ]),
                const SizedBox(height: 24),
                _groupCard([
                  _centerActionRow('Log Out', _logout),
                  Divider(height: 1, thickness: 1, color: cs.outlineVariant),
                  _centerActionRow('Delete Account', _deleteAccount),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---- Minimal / iOS-style building blocks (matching the customer profile) ----

  Widget _topCard(Vendor? vendor) {
    final cs = Theme.of(context).colorScheme;
    final name = vendor?.fullName.isNotEmpty == true ? vendor!.fullName : 'Your Name';
    final email = vendor?.email.trim() ?? '';
    return _groupCard([
      InkWell(
        onTap: vendor == null ? null : () => _editProfile(vendor),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: cs.surfaceContainerHighest, shape: BoxShape.circle),
                child: Icon(
                  vendor?.hasPhoto == true ? Icons.check_circle : Icons.person_rounded,
                  color: vendor?.hasPhoto == true ? cs.tertiary : cs.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.labelMd(color: cs.onSurface).copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email.isEmpty ? 'Tap to complete your profile' : email,
                      style: AppTextStyles.bodyMd(color: cs.onSurfaceVariant).copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.outline),
            ],
          ),
        ),
      ),
    ]);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 26, 10, 8),
        child: Text(
          text.toUpperCase(),
          style: AppTextStyles.labelSm(color: Theme.of(context).colorScheme.onSurfaceVariant).copyWith(letterSpacing: 0.5),
        ),
      );

  Widget _groupCard(List<Widget> children) {
    final cs = Theme.of(context).colorScheme;
    return Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );
  }

  static const Widget _insetDivider =
      Divider(height: 1, thickness: 1, indent: 52, color: AppColors.outlineVariant);

  Widget _navRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: cs.primary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelMd(color: cs.onSurface).copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTextStyles.bodyMd(color: cs.onSurfaceVariant).copyWith(fontSize: 13)),
                  ],
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: cs.outline),
          ],
        ),
      ),
    );
  }

  Widget _switchRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      child: Row(
        children: [
          Icon(icon, color: cs.primary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.labelMd(color: cs.onSurface).copyWith(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _valueTrailing(String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: AppTextStyles.bodyMd(color: Theme.of(context).colorScheme.onSurfaceVariant).copyWith(fontSize: 15)),
          const SizedBox(width: 2),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.outline),
        ],
      );

  Widget _centerActionRow(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.labelMd(color: Theme.of(context).colorScheme.error).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
