import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/login_register_screen.dart';
import 'user/user.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_provider.dart';

/// Lets horizontal lists (category rail, quick actions, …) be dragged with a
/// mouse and trackpad, not just touch — otherwise they can't be swiped on web
/// and desktop.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  // iOS-style rubber-band overscroll everywhere, instead of the Android glow.
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

void main() {
  runApp(const ProviderScope(child: EventFlowApp()));
}

class EventFlowApp extends ConsumerWidget {
  const EventFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    // "System" renders as light — dark only applies when explicitly chosen.
    final themeMode = ref.watch(appThemeModeProvider) == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;

    return MaterialApp(
      title: 'Hafla',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale == null) return const Locale('en');
        return supportedLocales.firstWhere(
          (locale) => locale.languageCode == deviceLocale.languageCode,
          orElse: () => const Locale('en'),
        );
      },
      builder: (context, child) {
        return Directionality(
          textDirection: AppLocalizations.isRtl(locale)
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const LoginRegisterScreen(),
      routes: {
        // The four tabs are destinations inside the shell, not routes of their
        // own — pushing them as pages is what used to rebuild the nav bar.
        '/home': (_) => const UserShellScreen(initialTab: UserTab.home),
        '/chat': (_) => const UserShellScreen(initialTab: UserTab.chat),
        '/checklist': (_) => const UserShellScreen(initialTab: UserTab.checklist),
        '/profile': (_) => const UserShellScreen(initialTab: UserTab.profile),
        '/plan-event': (_) => const PlanYourEventScreen(),
        '/edit-profile': (_) => const EditProfileScreen(),
        '/security-settings': (_) => const SecuritySettingsScreen(),
        '/help-center': (_) => const HelpCenterScreen(),
        '/notification-settings': (_) => const NotificationSettingsScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/create-wishlist': (_) => const CreateWishlistScreen(),
        '/wedding-registry': (_) => const WeddingRegistryScreen(),
      },
    );
  }
}
