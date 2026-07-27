import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../providers/user_tab_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class HelpCenterScreen extends ConsumerWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      body: SafeArea(
        child: Column(
          children: [
            const _HelpHeader(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: _HelpCard(
                        onContactSupport: () async {
                          final uri = Uri(scheme: 'tel', path: '+15550123456');
                          var opened = false;
                          try {
                            opened = await launchUrl(uri);
                          } catch (_) {
                            opened = false;
                          }
                          if (!opened && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr('common.could_not_start_phone'),
                                ),
                              ),
                            );
                          }
                        },
                        onLiveChat: () {
                          // Help centre sits on top of the shell: select the
                          // chat tab underneath, then reveal it.
                          ref.read(userTabProvider.notifier).state =
                              UserTab.chat;
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpHeader extends StatelessWidget {
  const _HelpHeader();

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
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
            color: context.palette.eventBlack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 38, height: 38),
          ),
          const SizedBox(width: 4),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: context.palette.eventPrimary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.park_rounded,
              color: AppColors.onPrimary,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr('common.app_name'),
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
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.onContactSupport, required this.onLiveChat});

  final Future<void> Function() onContactSupport;
  final VoidCallback onLiveChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: context.palette.eventMutedBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.eventBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('help.need_help'),
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineMd(
              color: context.palette.eventBlack,
            ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('help.subtitle'),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd(
              color: context.palette.eventMutedForeground,
            ).copyWith(fontSize: 14, letterSpacing: 0),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onContactSupport,
              icon: const Icon(Icons.headset_mic_rounded, size: 20),
              label: Text(context.tr('help.contact')),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: context.palette.eventPrimary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                textStyle: AppTextStyles.labelMd(
                  color: AppColors.onPrimary,
                ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: onLiveChat,
              icon: const Icon(Icons.chat_bubble_rounded, size: 19),
              label: Text(context.tr('help.live_chat')),
              style: OutlinedButton.styleFrom(
                backgroundColor: context.palette.eventBackground,
                foregroundColor: context.palette.eventPrimary,
                side: BorderSide(color: context.palette.eventBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                textStyle: AppTextStyles.labelMd(
                  color: context.palette.eventPrimary,
                ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
