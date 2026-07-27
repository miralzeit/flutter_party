import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The four destinations of the customer-facing shell.
///
/// Order matters: it is the order of the bar's items and the index into the
/// shell's [IndexedStack].
enum UserTab { home, chat, checklist, profile }

/// Which tab the shell is showing.
///
/// Anything that used to `push` a tab screen sets this instead, so the bar and
/// the surrounding chrome stay mounted rather than being rebuilt behind a page
/// transition.
final userTabProvider = StateProvider<UserTab>((ref) => UserTab.home);
