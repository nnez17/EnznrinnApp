import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/widgets/app_navigation_bar.dart';
import 'package:enznrinn/features/diary/presentation/diary_screen.dart';
import 'package:enznrinn/features/period_tracker/presentation/period_tracker_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_dashboard_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_history_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_target_screen.dart';
import 'package:enznrinn/features/settings/presentation/settings_screen.dart';
import 'package:enznrinn/features/wishlist/presentation/wishlist_screen.dart';
import 'package:enznrinn/app/providers.dart';

/// Route paths, kept in one place so navigation calls never use literals.
abstract final class AppRoutes {
  static const savings = '/savings';
  static const savingsHistory = '/savings/history';
  static const savingsTarget = '/savings/target';
  static const wishlist = '/wishlist';
  static const diary = '/diary';
  static const cycle = '/cycle';
  static const settings = '/settings';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.savings,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.savings,
                builder: (_, _) => const SavingsDashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (_, _) => const SavingsHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'target',
                    builder: (_, _) => const SavingsTargetScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.wishlist,
                builder: (_, _) => const WishlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.diary,
                builder: (_, _) => const DiaryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cycle,
                builder: (_, _) => const PeriodTrackerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Shell: branch content behind a floating navigation bar.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild the bar when appearance changes so its material swaps live.
    ref.watch(appSettingsProvider.select((s) => (s.appearance, s.themeMode)));

    // NOTE: no LiquidGlassLayer here. A layer paints its glass shapes *below*
    // its child, so wrapping the shell would draw every card behind the content
    // that covers it — the glass disappeared entirely. Each LiquidGlassSurface
    // owns a correctly-scoped layer instead (LiquidGlass.auto).
    return BackdropGroup(
      child: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppNavigationBar(
              currentIndex: navigationShell.currentIndex,
              onSelect: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Root widget: applies theme + appearance and hosts the router.
class EnznrinnApp extends ConsumerWidget {
  const EnznrinnApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final theme = AppTheme.resolve(
      settings.themeMode,
      settings.appearance,
      blurEnabled: settings.blurEnabled,
    );
    final router = ref.watch(routerProvider);
    final colors = theme.colors;

    return CupertinoApp.router(
      title: 'Enznrinn',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: CupertinoThemeData(
        brightness: colors.brightness,
        primaryColor: colors.primary,
        scaffoldBackgroundColor: colors.background,
        barBackgroundColor: colors.surfaceElevated,
        // Default text colour must follow the theme: a hardcoded black style
        // here is what made every default label invisible in dark mode.
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(
            fontFamily: 'SFProRounded',
            fontSize: 16,
            color: colors.textPrimary,
          ),
        ),
      ),
      builder: (context, child) => AppThemeScope(
        theme: theme,
        child: _SystemChrome(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// Keeps the status bar icon brightness in sync with the active theme.
class _SystemChrome extends StatelessWidget {
  const _SystemChrome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: const Color(0x00000000),
              systemNavigationBarColor: colors.background,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: const Color(0x00000000),
              systemNavigationBarColor: colors.background,
            ),
      child: child,
    );
  }
}
