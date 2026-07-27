import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/event_provider.dart';
import '../../providers/user_tab_provider.dart';
import '../../widgets/user_bottom_nav.dart';
import '../chat_screen.dart';
import '../checklist_screen.dart';
import '../event_flow_home_screen.dart';
import '../profile_screen.dart';

/// Host for the four customer tabs.
///
/// The bar and this [Scaffold] are built once; switching tabs only changes the
/// [IndexedStack] index, so nothing is torn down, no route transition plays,
/// and each tab keeps its scroll position and state.
class UserShellScreen extends ConsumerStatefulWidget {
  const UserShellScreen({super.key, this.initialTab});

  /// Tab to open on. Omit to resume whatever tab the shell was last on.
  final UserTab? initialTab;

  @override
  ConsumerState<UserShellScreen> createState() => _UserShellScreenState();
}

class _UserShellScreenState extends ConsumerState<UserShellScreen> {
  @override
  void initState() {
    super.initState();
    final initialTab = widget.initialTab;
    if (initialTab != null) {
      ref.read(userTabProvider.notifier).state = initialTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(userTabProvider);
    final activeEvent = ref.watch(activeEventProvider);

    return Scaffold(
      body: IndexedStack(
        index: currentTab.index,
        children: [
          const EventFlowHomeScreen(),
          const ChatScreen(),
          ChecklistScreen(eventName: activeEvent?.eventName ?? 'Your Event'),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: const UserBottomNav(),
    );
  }
}
