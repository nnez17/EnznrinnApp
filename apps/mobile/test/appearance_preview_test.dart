import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/features/settings/presentation/settings_screen.dart';

/// The appearance thumbnails are the only place the three materials are shown
/// side by side, so they must render at their real size without overflowing —
/// and they must actually differ from one another.
void main() {
  Future<void> pump(
    WidgetTester tester,
    AppAppearance appearance,
    AppThemeMode mode,
  ) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: AppThemeScope(
          theme: AppTheme.resolve(mode, AppAppearance.modernIOS),
          child: Center(
            child: AppearancePreview(
              appearance: appearance,
              themeMode: mode,
              width: 84,
              height: 58,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  for (final mode in AppThemeMode.values) {
    for (final appearance in AppAppearance.values) {
      testWidgets(
        'thumbnail renders: ${appearance.name} / ${mode.name}',
        (tester) async {
          await pump(tester, appearance, mode);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('each material gets its own widget, not a shared swatch', (
    tester,
  ) async {
    await pump(tester, AppAppearance.liquidGlass, AppThemeMode.light);
    expect(find.byType(LiquidGlassSurface), findsOneWidget);
    expect(find.byType(RegularGlassSurface), findsNothing);

    await pump(tester, AppAppearance.regularGlass, AppThemeMode.light);
    expect(find.byType(RegularGlassSurface), findsOneWidget);
    expect(find.byType(LiquidGlassSurface), findsNothing);

    await pump(tester, AppAppearance.modernIOS, AppThemeMode.light);
    expect(find.byType(LiquidGlassSurface), findsNothing);
    expect(find.byType(RegularGlassSurface), findsNothing);
  });
}
