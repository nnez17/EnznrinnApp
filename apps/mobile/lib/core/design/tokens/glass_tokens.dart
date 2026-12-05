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
///
/// Dark values are deliberately different, not scaled light ones: a dark slab
/// needs more tint (text sits on it), a fainter rim (white rims go milky on
/// black) and a much stronger shadow (depth reads from the shadow, not the
/// tint).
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
    required this.lightRimOpacity,
    required this.darkRimOpacity,
    required this.rimWidth,
    required this.lightInnerShadowOpacity,
    required this.darkInnerShadowOpacity,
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

  /// Opacity of the lit rim that outlines the slab. This is what makes the
  /// outline read as a bevel instead of a hairline border.
  final double lightRimOpacity;
  final double darkRimOpacity;

  /// Rim thickness in logical pixels.
  final double rimWidth;

  /// Inner shadow that gives the slab thickness.
  final double lightInnerShadowOpacity;
  final double darkInnerShadowOpacity;

  /// Liquid Glass adds a refraction gradient; Regular Glass stays flat.
  final bool hasReflection;

  double tintOpacity(AppColors c) =>
      c.isDark ? darkTintOpacity : lightTintOpacity;
  double borderOpacity(AppColors c) =>
      c.isDark ? darkBorderOpacity : lightBorderOpacity;
  double shadowOpacity(AppColors c) =>
      c.isDark ? darkShadowOpacity : lightShadowOpacity;
  double innerShadowOpacity(AppColors c) =>
      c.isDark ? darkInnerShadowOpacity : lightInnerShadowOpacity;
  double rimOpacity(AppColors c) =>
      c.isDark ? darkRimOpacity : lightRimOpacity;

  /// Liquid Glass: heavy blur, layered reflections, dense dark slab.
  static const GlassTokens liquid = GlassTokens(
    blurSigma: 30,
    // Thin tint on purpose: an opaque slab hides the very blur that makes it
    // glass. Text contrast is carried by the shadow + rim, not by opacity.
    // Near-clear in light mode: a white tint over a bright scene only makes
    // the slab look milky. The colour comes from the backdrop, amplified by the
    // saturation boost in the backdrop filter.
    lightTintOpacity: 0.06,
    darkTintOpacity: 0.20,
    lightBorderOpacity: 0.55,
    darkBorderOpacity: 0.20,
    lightShadowOpacity: 0.14,
    darkShadowOpacity: 0.50,
    highlightOpacity: 0.62,
    lightRimOpacity: 0.85,
    darkRimOpacity: 0.50,
    rimWidth: 1.4,
    lightInnerShadowOpacity: 0.07,
    darkInnerShadowOpacity: 0.28,
    hasReflection: true,
  );

  /// Regular Glass: simpler, cheaper material.
  static const GlassTokens regular = GlassTokens(
    blurSigma: 14,
    lightTintOpacity: 0.52,
    darkTintOpacity: 0.66,
    lightBorderOpacity: 0.30,
    darkBorderOpacity: 0.14,
    lightShadowOpacity: 0.07,
    darkShadowOpacity: 0.28,
    highlightOpacity: 0,
    lightRimOpacity: 0,
    darkRimOpacity: 0,
    rimWidth: 0.9,
    lightInnerShadowOpacity: 0,
    darkInnerShadowOpacity: 0,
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
    darkShadowOpacity: 0.20,
    highlightOpacity: 0,
    lightRimOpacity: 0,
    darkRimOpacity: 0,
    rimWidth: 0.9,
    lightInnerShadowOpacity: 0,
    darkInnerShadowOpacity: 0,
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
