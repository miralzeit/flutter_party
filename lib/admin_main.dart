import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin/theme/admin_theme.dart';
import 'admin/widgets/admin_shell.dart';
import 'theme/theme_mode_provider.dart';

/// Enables mouse/trackpad drag-scrolling and iOS-style overscroll for the
/// desktop-first admin panel.
class _AdminScrollBehavior extends MaterialScrollBehavior {
  const _AdminScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

/// Separate entry point for the Hafla Admin Panel — run with
/// `flutter run -t lib/admin_main.dart`. Deliberately its own `main()`,
/// theme and Riverpod scope: this is a distinct internal tool (dense,
/// desktop-first, darker "Corporate Modern" palette) from the vendor-facing
/// mobile app in `lib/main.dart`, not a tab bolted onto it.
void main() {
  runApp(const ProviderScope(child: EventFlowAdminApp()));
}

class EventFlowAdminApp extends ConsumerWidget {
  const EventFlowAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shares the same persisted appearance preference as the rest of the
    // product. "System" renders as light — dark only applies when explicitly
    // chosen.
    final themeMode = ref.watch(appThemeModeProvider) == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    return MaterialApp(
      title: 'Hafla — Admin',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AdminScrollBehavior(),
      theme: AdminTheme.theme,
      darkTheme: AdminTheme.dark,
      themeMode: themeMode,
      home: const AdminShell(),
    );
  }
}
