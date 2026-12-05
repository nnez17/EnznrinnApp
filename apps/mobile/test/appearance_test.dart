import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_colors.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/widgets/app_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

Widget _host(AppAppearance appearance, AppThemeMode mode, Widget child) {
  final theme = AppTheme.resolve(mode, appearance);
  return CupertinoApp(
    home: AppThemeScope(
      theme: theme,
      child: Center(child: child),
    ),
  );
}

void main() {
  group('appearance surfaces', () {
    testWidgets('modern iOS never paints a glass material', (tester) async {
      await tester.pumpWidget(
        _host(
          AppAppearance.modernIOS,
          AppThemeMode.light,
          const AppSurface(child: SizedBox(width: 100, height: 40)),
        ),
      );
      expect(find.byType(LiquidGlassSurface), findsNothing);
      expect(find.byType(RegularGlassSurface), findsNothing);
    });

    testWidgets('liquid glass uses its own material', (tester) async {
      await tester.pumpWidget(
        _host(
          AppAppearance.liquidGlass,
          AppThemeMode.dark,
          const AppSurface(child: SizedBox(width: 100, height: 40)),
        ),
      );
      expect(find.byType(LiquidGlassSurface), findsOneWidget);
      expect(find.byType(RegularGlassSurface), findsNothing);
    });

    testWidgets('regular glass uses its own material', (tester) async {
      await tester.pumpWidget(
        _host(
          AppAppearance.regularGlass,
          AppThemeMode.kharin,
          const AppSurface(child: SizedBox(width: 100, height: 40)),
        ),
      );
      expect(find.byType(RegularGlassSurface), findsOneWidget);
      expect(find.byType(LiquidGlassSurface), findsNothing);
    });

    test('appearance and theme resolve independently', () {
      for (final mode in AppThemeMode.values) {
        for (final appearance in AppAppearance.values) {
          final theme = AppTheme.resolve(mode, appearance);
          expect(theme.mode, mode);
          expect(theme.style, appearance);
          expect(theme.colors, mode.colors);
        }
      }
    });

    test('glass tokens differ between liquid and regular', () {
      expect(GlassTokens.liquid.blurSigma, isNot(GlassTokens.regular.blurSigma));
      expect(GlassTokens.liquid.highlightOpacity, greaterThan(0));
      expect(GlassTokens.regular.highlightOpacity, 0);
      expect(GlassTokens.regular.hasReflection, isFalse);
      expect(GlassTokens.liquid.hasReflection, isTrue);
    });

    test('blur fallback keeps the surface opaque', () {
      final spec = AppearanceSpec.resolve(
        AppAppearance.liquidGlass,
        blurEnabled: false,
      );
      expect(spec.blurEnabled, isFalse);
      expect(spec.glass.blurSigma, 0);
      expect(spec.glass.tintOpacity(AppColors.light), greaterThan(0.9));
    });

    test('liquid glass stays thin enough to show its own blur', () {
      // A tint near 1.0 turns the slab into a card and hides the blur, which is
      // the failure this pins: glass has to be mostly see-through.
      expect(GlassTokens.liquid.tintOpacity(AppColors.light), lessThan(0.25));
      expect(GlassTokens.liquid.tintOpacity(AppColors.dark), lessThan(0.35));
      // ...while regular glass is allowed to be denser (it has no refraction).
      expect(
        GlassTokens.regular.tintOpacity(AppColors.dark),
        greaterThan(GlassTokens.liquid.tintOpacity(AppColors.dark)),
      );
    });

    test('liquid glass has a lit rim; regular glass does not', () {
      expect(GlassTokens.liquid.rimOpacity(AppColors.light), greaterThan(0.5));
      expect(GlassTokens.liquid.rimWidth, greaterThan(1));
      expect(GlassTokens.regular.rimOpacity(AppColors.light), 0);
      expect(GlassTokens.flat.rimOpacity(AppColors.dark), 0);
    });
  });

  group('buttons', () {
    testWidgets('primary button fires the callback', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          AppAppearance.modernIOS,
          AppThemeMode.light,
          AppButton(title: 'Simpan', onPressed: () => taps++),
        ),
      );
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('disabled button ignores taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          AppAppearance.modernIOS,
          AppThemeMode.light,
          AppButton(
            title: 'Simpan',
            disabled: true,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(taps, 0);
    });
  });
}
