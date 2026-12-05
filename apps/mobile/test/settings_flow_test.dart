import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/network/api_client.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/features/settings/presentation/settings_screen.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hosts the settings screen with a live provider container so selection
/// changes go through the real controller and the real persistence layer.
Future<SharedPreferences> _pump(
  WidgetTester tester, {
  AppThemeMode initialTheme = AppThemeMode.light,
  AppAppearance initialAppearance = AppAppearance.modernIOS,
}) async {
  await tester.binding.setSurfaceSize(const Size(500, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({
    '@enznrinn_theme': initialTheme.name,
    '@enznrinn_appearance': initialAppearance.name,
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      preferencesStoreProvider.overrideWithValue(PreferencesStore(prefs)),
      // Settings only needs the network for the update check, which the test
      // never triggers.
      apiClientProvider.overrideWithValue(ApiClient(baseUrl: 'http://127.0.0.1:1')),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(appSettingsProvider);
          final theme = AppTheme.resolve(
            settings.themeMode,
            settings.appearance,
            blurEnabled: settings.blurEnabled,
          );
          return CupertinoApp(
            home: AppThemeScope(
              theme: theme,
              child: const SettingsScreen(),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('lists all three appearances and all three themes',
      (tester) async {
    await _pump(tester);
    for (final appearance in AppAppearance.values) {
      expect(find.text(appearance.label), findsOneWidget);
    }
    // "Kharin" is both a theme and the profile name, so it may appear twice.
    for (final mode in AppThemeMode.values) {
      expect(find.text(mode.label), findsWidgets);
    }
  });

  testWidgets('selecting Liquid Glass switches the live material and persists',
      (tester) async {
    final prefs = await _pump(tester);
    await tester.tap(find.text(AppAppearance.liquidGlass.label));
    await tester.pumpAndSettle();

    // Persisted immediately.
    expect(prefs.getString('@enznrinn_appearance'), 'liquidGlass');
    // The whole screen now renders with the liquid material.
    final scope = tester.widget<AppThemeScope>(
      find.byType(AppThemeScope).first,
    );
    expect(scope.theme.style, AppAppearance.liquidGlass);
    expect(
      find.byType(LiquidGlassSurface, skipOffstage: false),
      findsWidgets,
    );
  });

  testWidgets('selecting Regular Glass uses the plain material', (tester) async {
    final prefs = await _pump(tester);
    await tester.tap(find.text(AppAppearance.regularGlass.label));
    await tester.pumpAndSettle();

    expect(prefs.getString('@enznrinn_appearance'), 'regularGlass');
    final scope = tester.widget<AppThemeScope>(
      find.byType(AppThemeScope).first,
    );
    expect(scope.theme.style, AppAppearance.regularGlass);
    expect(
      find.byType(RegularGlassSurface, skipOffstage: false),
      findsWidgets,
    );
  });

  testWidgets('theme changes persist without touching appearance',
      (tester) async {
    final prefs = await _pump(
      tester,
      initialAppearance: AppAppearance.liquidGlass,
    );
    final darkTheme = find.text(AppThemeMode.dark.label).first;
    await tester.ensureVisible(darkTheme);
    await tester.tap(darkTheme);
    await tester.pumpAndSettle();

    expect(prefs.getString('@enznrinn_theme'), 'dark');
    expect(prefs.getString('@enznrinn_appearance'), 'liquidGlass');
  });

  testWidgets('Kharin theme applies its own primary color', (tester) async {
    final prefs = await _pump(tester);
    final kharinTheme = find.text(AppThemeMode.kharin.label).first;
    await tester.ensureVisible(kharinTheme);
    await tester.tap(kharinTheme);
    await tester.pumpAndSettle();

    expect(prefs.getString('@enznrinn_theme'), 'kharin');
    final scope = tester.widget<AppThemeScope>(
      find.byType(AppThemeScope).first,
    );
    expect(scope.theme.colors.primary, AppThemeMode.kharin.colors.primary);
    expect(scope.theme.style, AppAppearance.modernIOS);
  });

  testWidgets('blur toggle persists and drops the blur sigma', (tester) async {
    final prefs = await _pump(
      tester,
      initialAppearance: AppAppearance.liquidGlass,
    );
    await tester.tap(find.byKey(const ValueKey('blur-switch')));
    await tester.pumpAndSettle();

    expect(prefs.getBool('@enznrinn_blur'), isFalse);
    final scope = tester.widget<AppThemeScope>(
      find.byType(AppThemeScope).first,
    );
    expect(scope.theme.appearance.blurEnabled, isFalse);
    expect(scope.theme.glass.blurSigma, 0);
  });
}
