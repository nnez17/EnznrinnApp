import 'package:flutter/widgets.dart';

import 'package:enznrinn/core/design/tokens/app_colors.dart';

/// Appearance variants (PRD §5). Selected independently from [AppThemeMode].
enum AppAppearance {
  modernIOS('Modern iOS', 'Bersih, solid, dan terasa native'),
  liquidGlass('Liquid Glass', 'Material tembus cahaya dengan pantulan halus'),
  regularGlass('Regular Glass', 'Glassmorphism sederhana dan tenang');

  const AppAppearance(this.label, this.description);

  final String label;
  final String description;
}

/// Theme variants (PRD §6). Colors come from [AppColors]; appearance never
/// overrides them.
enum AppThemeMode {
  light('Terang'),
  dark('Gelap'),
  kharin('Kharin');

  const AppThemeMode(this.label);

  final String label;

  AppColors get colors => switch (this) {
        AppThemeMode.light => AppColors.light,
        AppThemeMode.dark => AppColors.dark,
        AppThemeMode.kharin => AppColors.kharin,
      };
}

/// Tunable glass material values (DESIGN.md §4). Each appearance owns its own
/// values; a glass surface never reads the other style's numbers.
@immutable
class GlassTokens {
  const GlassTokens({
    required this.blurSigma,
    required this.lightTintOpacity,
    required this.darkTintOpacity,
    required this.lightBorderOpacity,
    required this.darkBorderOpacity,
    required this.lightShadowOpacity,
    required this.darkShadowOpacity,
    required this.highlightOpacity,
    required this.hasReflection,
  });

  final double blurSigma;
  final double lightTintOpacity;
  final double darkTintOpacity;
  final double lightBorderOpacity;
  final double darkBorderOpacity;
  final double lightShadowOpacity;
  final double darkShadowOpacity;

  /// Edge reflection strength. Zero for Regular Glass.
  final double highlightOpacity;

  /// Liquid Glass adds a refraction gradient; Regular Glass stays flat.
  final bool hasReflection;

  double tintOpacity(AppColors c) => c.isDark ? darkTintOpacity : lightTintOpacity;
  double borderOpacity(AppColors c) =>
      c.isDark ? darkBorderOpacity : lightBorderOpacity;
  double shadowOpacity(AppColors c) =>
      c.isDark ? darkShadowOpacity : lightShadowOpacity;

  /// Liquid Glass: heavy blur, layered reflections.
  static const GlassTokens liquid = GlassTokens(
    blurSigma: 24,
    lightTintOpacity: 0.62,
    darkTintOpacity: 0.30,
    lightBorderOpacity: 0.48,
    darkBorderOpacity: 0.26,
    lightShadowOpacity: 0.12,
    darkShadowOpacity: 0.22,
    highlightOpacity: 0.34,
    hasReflection: true,
  );

  /// Regular Glass: simpler, cheaper material.
  static const GlassTokens regular = GlassTokens(
    blurSigma: 13,
    lightTintOpacity: 0.55,
    darkTintOpacity: 0.44,
    lightBorderOpacity: 0.28,
    darkBorderOpacity: 0.24,
    lightShadowOpacity: 0.08,
    darkShadowOpacity: 0.14,
    highlightOpacity: 0,
    hasReflection: false,
  );

  /// Fallback used when the device should not pay for blur.
  static const GlassTokens flat = GlassTokens(
    blurSigma: 0,
    lightTintOpacity: 0.94,
    darkTintOpacity: 0.92,
    lightBorderOpacity: 0.30,
    darkBorderOpacity: 0.24,
    lightShadowOpacity: 0.08,
    darkShadowOpacity: 0.16,
    highlightOpacity: 0,
    hasReflection: false,
  );
}

/// Resolved appearance configuration consumed by the design widgets.
@immutable
class AppearanceSpec {
  const AppearanceSpec({
    required this.appearance,
    required this.glass,
    required this.blurEnabled,
  });

  final AppAppearance appearance;
  final GlassTokens glass;

  /// False when blur is disabled (low-end device or reduced transparency).
  final bool blurEnabled;

  bool get isGlass => appearance != AppAppearance.modernIOS;

  static AppearanceSpec resolve(
    AppAppearance appearance, {
    bool blurEnabled = true,
  }) {
    final tokens = switch (appearance) {
      AppAppearance.modernIOS => GlassTokens.flat,
      AppAppearance.liquidGlass => GlassTokens.liquid,
      AppAppearance.regularGlass => GlassTokens.regular,
    };
    return AppearanceSpec(
      appearance: appearance,
      glass: blurEnabled ? tokens : GlassTokens.flat,
      blurEnabled: blurEnabled,
    );
  }
}
