import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Liquid Glass — real iOS-27-style glass, via `liquid_glass_renderer`.
///
/// That package owns the optics: refraction through a rounded bevel, frost,
/// tint, a directional glint, a dark contour border and an inner shadow, fitted
/// against captures of Apple's material. It renders full glass where Impeller +
/// Flutter GPU are available and switches to its own `FakeGlass` (frost + tint,
/// no refraction) everywhere else — including web, which is what the widget
/// previewer runs.
///
/// This widget is the app-side adapter: it maps [AppThemeMode] onto the iOS 27
/// presets, keeps the DESIGN.md glass tokens as the source of truth for
/// thickness, and preserves the existing API so no feature screen changes.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.radius = AppRadius.xl,
    this.padding,
    this.tint,
    this.borderRadius,
    this.blurEnabled,
    this.highlight = true,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Optional override for tinted glass (e.g. primary-tinted controls).
  final Color? tint;
  final BorderRadius? borderRadius;
  final bool? blurEnabled;

  /// Kept for call-site compatibility; the renderer decides its own highlights.
  final bool highlight;

  /// Disable the drop shadow for surfaces that sit inside another material.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final glass = theme.glass;
    final brightness = colors.brightness;
    final dark = colors.isDark;
    final effectiveRadius = borderRadius?.topLeft.x ?? radius;

    // `tintAmount` is the iOS 27 Liquid Glass slider (0 clear … 1 tinted). The
    // app's own tint token maps onto it so the appearance still follows
    // DESIGN.md rather than the package's defaults.
    final tintAmount = glass.tintOpacity(colors).clamp(0.0, 1.0);

    final settings = LiquidGlassSettings.ios27Regular(
      brightness: brightness,
      tintAmount: tintAmount,
    );

    // Use the package's fitted appearance, not a raw alpha tint: the preset
    // carries the neutral wash, the dark contour border and the glint. Handing
    // it a near-transparent colour (the DESIGN.md tint token) erased the border
    // and the slab vanished into the backdrop.
    //
    // The app tint only overrides the *hue*: an explicit [tint] (a tinted
    // control) is passed through, otherwise the theme accent is mixed in so
    // Kharin's glass stays pink and dark mode's stays blue rather than grey.
    final accentTint = tint ?? colors.primary;
    final appearance = LiquidGlassAppearance.ios27Regular(
      brightness: brightness,
      tint: accentTint.withValues(alpha: dark ? 0.18 : 0.10),
    );

    // `auto` renders on the ancestor LiquidGlassLayer when there is one (the
    // app shell provides it, so every surface on a screen shares one backdrop
    // capture) and creates its own layer otherwise.
    final surface = LiquidGlass.auto(
      settings: settings,
      appearance: appearance,
      shape: LiquidRoundedSuperellipse(borderRadius: effectiveRadius),
      shadows: shadow
          ? [
              BoxShadow(
                color: colors.shadow.withValues(
                  alpha: glass.shadowOpacity(colors),
                ),
                offset: Offset(0, dark ? 16 : 11),
                blurRadius: dark ? 34 : 28,
              ),
            ]
          : const [],
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );

    return surface;
  }
}

/// Regular Glass — flat glassmorphism: tint, one blur, thin rim.
///
/// No refraction, no specular, no light band; cheaper than
/// [LiquidGlassSurface] by design.
class RegularGlassSurface extends StatelessWidget {
  const RegularGlassSurface({
    super.key,
    required this.child,
    this.radius = AppRadius.large,
    this.padding,
    this.borderRadius,
    this.blurEnabled,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final bool? blurEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final glass = theme.glass;
    final r = borderRadius ?? BorderRadius.all(Radius.circular(radius));
    final allowBlur = blurEnabled ?? theme.appearance.blurEnabled;

    final tintColor = colors.glassTint.withValues(
      alpha: glass.tintOpacity(colors),
    );
    final rimColor = colors.glassBorder.withValues(
      alpha: glass.borderOpacity(colors),
    );

    final surface = DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          side: BorderSide(color: rimColor, width: 0.9),
          borderRadius: r,
        ),
        color: tintColor,
        shadows: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: glass.shadowOpacity(colors)),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );

    return ClipRSuperellipse(
      borderRadius: r,
      child: BackdropFilter.grouped(
        enabled: allowBlur && glass.blurSigma > 0,
        filter: ui.ImageFilter.blur(
          sigmaX: glass.blurSigma,
          sigmaY: glass.blurSigma,
        ),
        child: surface,
      ),
    );
  }
}

/// Chooses the material widget for the active appearance. Kept as a thin
/// dispatcher so each glass implementation stays independent.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding,
    this.radius = AppRadius.large,
    this.glass = true,
    this.tint,
    this.blur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  /// When false, paints an elevated solid surface (Modern iOS card).
  final bool glass;
  final Color? tint;

  /// List rows and repeated surfaces disable blur: the tint still reads as
  /// glass, but the compositor does not blur once per row.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    if (!glass) {
      return _SolidSurface(radius: radius, padding: padding, child: child);
    }
    return switch (theme.style) {
      AppAppearance.liquidGlass => LiquidGlassSurface(
        radius: radius,
        padding: padding,
        tint: tint,
        blurEnabled: blur ? null : false,
        child: child,
      ),
      AppAppearance.regularGlass => RegularGlassSurface(
        radius: radius,
        padding: padding,
        blurEnabled: blur ? null : false,
        child: child,
      ),
      AppAppearance.modernIOS => _SolidSurface(
        radius: radius,
        padding: padding,
        child: child,
      ),
    };
  }
}

class _SolidSurface extends StatelessWidget {
  const _SolidSurface({
    required this.radius,
    required this.padding,
    required this.child,
  });

  final double radius;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final r = BorderRadius.all(Radius.circular(radius));
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          side: BorderSide(
            color: colors.isDark
                ? colors.glassBorder.withValues(alpha: 0.06)
                : colors.border.withValues(alpha: 0.7),
            width: 0.8,
          ),
          borderRadius: r,
        ),
        color: colors.surfaceElevated,
        shadows: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: colors.isDark ? 0.5 : 1),
            blurRadius: colors.isDark ? 22 : 14,
            offset: Offset(0, colors.isDark ? 10 : 6),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: r,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}
