import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/chat_provider.dart';
import '../providers/event_provider.dart';
import '../services/chat_api_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'checklist_screen.dart';
import 'event_flow_home_screen.dart';
import 'profile_screen.dart';

const bool _skipChatBackend = bool.fromEnvironment(
  'SKIP_CHAT_BACKEND',
  defaultValue: false,
);
const bool _skipCreateEventBackend = bool.fromEnvironment(
  'SKIP_CREATE_EVENT_BACKEND',
  defaultValue: false,
);

enum _ChatRole { assistant, user }

class _ChatMessage {
  const _ChatMessage({
    required this.role,
    required this.text,
    required this.timestamp,
  });

  final _ChatRole role;
  final String text;
  final DateTime timestamp;
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    _ChatMessage(
      role: _ChatRole.assistant,
      text:
          "Hello! I'm your Hafla Assistant. Need help finding the perfect venue, managing your budget, or choosing a catering package? Ask me anything!",
      timestamp: DateTime(2024, 1, 1, 10, 2),
    ),
  ];
  var _isSending = false;

  bool get _useLocalChatData => _skipChatBackend || _skipCreateEventBackend;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? prompt]) async {
    final message = (prompt ?? _messageController.text).trim();
    if (message.isEmpty || _isSending) return;

    setState(() {
      _messages.add(
        _ChatMessage(
          role: _ChatRole.user,
          text: message,
          timestamp: DateTime.now(),
        ),
      );
      _isSending = true;
      _messageController.clear();
    });
    _scrollToBottom();

    try {
      final reply = _useLocalChatData
          ? ChatReply(message: _localReplyFor(message))
          : await ref.read(chatApiServiceProvider).sendMessage(message);
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            role: _ChatRole.assistant,
            text: reply.message,
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _localReplyFor(String message) {
    if (message.toLowerCase().contains('bethlehem')) {
      return 'I can shortlist elegant venues in Bethlehem based on your guest count, budget, and preferred style.';
    }
    return 'I can help with that. Share your budget, guest count, and event style so I can make a practical recommendation.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      body: SafeArea(
        child: Column(
          children: [
            const _ChatHeader(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    children: [
                      const _ChatIntroHeader(),
                      const SizedBox(height: 20),
                      for (final message in _messages) ...[
                        _MessageBubble(message: message),
                        const SizedBox(height: 14),
                      ],
                      if (_isSending) ...[
                        const _TypingBubble(),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            _QuickActions(onSend: _sendMessage),
            _MessageInputBar(
              controller: _messageController,
              isSending: _isSending,
              onSend: () => _sendMessage(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _ChatBottomNav(),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.palette.eventBackground,
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 68),
            child: Row(
              children: [
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: context.palette.eventBlack,
                ),
                const _AssistantAvatar(size: 38),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('chat.assistant_name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppTextStyles.labelMd(
                              color: context.palette.eventBlack,
                            ).copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: context.palette.eventAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('chat.online'),
                            style:
                                AppTextStyles.labelSm(
                                  color: context.palette.eventMutedForeground,
                                ).copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.1,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'More',
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (sheetContext) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: Icon(Icons.help_outline_rounded, color: sheetContext.palette.eventPrimary),
                            title: const Text('Help & Support'),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              Navigator.of(context).pushNamed('/help-center');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.more_vert_rounded),
                  color: context.palette.eventBlack,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Divider(height: 1, color: context.palette.eventBorder),
        ],
      ),
    );
  }
}

class _AssistantAvatar extends StatelessWidget {
  const _AssistantAvatar({this.size = 32, this.glow = false});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.palette.eventPrimary, context.palette.eventPrimaryLight],
        ),
        shape: BoxShape.circle,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: context.palette.eventPrimary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        color: AppColors.onPrimary,
        size: size * 0.52,
      ),
    );
  }
}

class _ChatIntroHeader extends StatelessWidget {
  const _ChatIntroHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 6),
        const _AssistantAvatar(size: 66, glow: true),
        const SizedBox(height: 14),
        Text(
          context.tr('chat.assistant_name'),
          style: AppTextStyles.headlineMd(color: context.palette.eventBlack)
              .copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
        ),
        const SizedBox(height: 5),
        Text(
          'Your AI event-planning assistant',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground),
        ),
        const SizedBox(height: 18),
        Center(child: _TodayPill()),
      ],
    );
  }
}

class _TodayPill extends StatelessWidget {
  const _TodayPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: context.palette.eventMutedBackground,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        context.tr('chat.today'),
        style: AppTextStyles.labelSm(
          color: context.palette.eventMutedForeground,
        ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.1),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == _ChatRole.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              const _AssistantAvatar(size: 30),
              const SizedBox(width: 9),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? null : context.palette.eventBackground,
                      gradient: isUser
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                context.palette.eventPrimary,
                                context.palette.eventPrimaryLight,
                              ],
                            )
                          : null,
                      border: isUser
                          ? null
                          : Border.all(color: context.palette.eventBorder),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isUser ? 18 : 6),
                        bottomRight: Radius.circular(isUser ? 6 : 18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: context.palette.eventShadow,
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: isUser
                        ? Text(
                            message.text,
                            style: AppTextStyles.bodyMd(
                              color: AppColors.onPrimary,
                            ).copyWith(fontSize: 15, letterSpacing: 0),
                          )
                        : _AssistantMessageText(text: message.text),
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      _formatTime(message.timestamp),
                      style: AppTextStyles.labelSm(
                        color: context.palette.eventMutedForeground,
                      ).copyWith(fontSize: 11, letterSpacing: 0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantMessageText extends StatelessWidget {
  const _AssistantMessageText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const intro = "Hello! I'm your Hafla Assistant.";
    final baseStyle = AppTextStyles.bodyMd(
      color: context.palette.eventBlack,
    ).copyWith(fontSize: 15, letterSpacing: 0);
    if (!text.startsWith(intro)) return Text(text, style: baseStyle);

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(
            text: intro,
            style: baseStyle.copyWith(fontWeight: FontWeight.w900),
          ),
          TextSpan(text: text.substring(intro.length)),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AssistantAvatar(size: 30),
          SizedBox(width: 9),
          _TypingDots(),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.palette.eventBackground,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(6),
          bottomRight: Radius.circular(18),
        ),
        border: Border.all(color: context.palette.eventBorder),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                _Dot(phase: (_controller.value + i * 0.22) % 1.0,
                    color: context.palette.eventMutedForeground),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.phase, required this.color});

  final double phase;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // A gentle bounce: dots rise and brighten out of phase with each other.
    final wave = math.sin(phase * math.pi);
    return Transform.translate(
      offset: Offset(0, -3 * wave),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.4 + 0.6 * wave),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onSend});

  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final prompts = [
      _QuickPrompt(Icons.location_on_rounded, context.tr('chat.quick_venue')),
      _QuickPrompt(Icons.payments_rounded, context.tr('chat.quick_budget')),
      _QuickPrompt(Icons.restaurant_rounded, context.tr('chat.quick_catering')),
    ];

    return Container(
      color: context.palette.eventPageBackground,
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        itemBuilder: (context, index) {
          final prompt = prompts[index];
          return OutlinedButton.icon(
            onPressed: () => onSend(prompt.text),
            icon: Icon(prompt.icon, size: 16, color: context.palette.eventPrimary),
            label: Text(prompt.text),
            style: OutlinedButton.styleFrom(
              backgroundColor: context.palette.eventSelectedBackground,
              foregroundColor: context.palette.eventBlack,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              textStyle: AppTextStyles.labelSm(
                color: context.palette.eventBlack,
              ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemCount: prompts.length,
      ),
    );
  }
}

class _QuickPrompt {
  const _QuickPrompt(this.icon, this.text);

  final IconData icon;
  final String text;
}

class _MessageInputBar extends StatelessWidget {
  const _MessageInputBar({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
      decoration: BoxDecoration(
        color: context.palette.eventBackground,
        border: Border(top: BorderSide(color: context.palette.eventBorder)),
      ),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.add_rounded,
            foreground: context.palette.eventDarkIcon,
            background: context.palette.eventMutedBackground,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (sheetContext) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final option in const [
                      (Icons.photo_outlined, 'Photo'),
                      (Icons.insert_drive_file_outlined, 'Document'),
                    ])
                      ListTile(
                        leading: Icon(option.$1, color: sheetContext.palette.eventPrimary),
                        title: Text(option.$2),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Attachments are not available in this demo.')),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: context.tr('chat.input_hint'),
                suffixIcon: Icon(
                  Icons.mic_none_rounded,
                  color: context.palette.eventMutedForeground,
                ),
                filled: true,
                fillColor: context.palette.eventMutedBackground,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          _CircleIconButton(
            icon: Icons.send_rounded,
            foreground: AppColors.onPrimary,
            background: context.palette.eventPrimary,
            onPressed: isSending ? null : onSend,
            isLoading: isSending,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.foreground,
    required this.background,
    required this.onPressed,
    this.isLoading = false,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: IconButton.filled(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: background.withValues(alpha: 0.7),
        ),
        icon: isLoading
            ? SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  color: foreground,
                  strokeWidth: 2.1,
                ),
              )
            : Icon(icon, color: foreground, size: 21),
      ),
    );
  }
}

class _ChatBottomNav extends ConsumerWidget {
  const _ChatBottomNav();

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
              active: true,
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
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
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

String _formatTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}
