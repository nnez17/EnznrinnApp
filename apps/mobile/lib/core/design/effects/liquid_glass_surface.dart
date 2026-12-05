import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_shadows.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Soft floating drop shadow matching `liquid_glass_renderer`'s iOS 27 preset.
const List<BoxShadow> _liquidGlassShadows = [
  BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8)),
];

/// Liquid Glass — iOS-27-style translucent material powered by
/// `liquid_glass_renderer` (`whynotmake-it/flutter_liquid_glass`).
///
/// Uses the package's fitted `LiquidGlassSettings.ios27Regular` and
/// `LiquidGlassAppearance.ios27Regular` presets so refraction, frost, glint,
/// bevel contour, and inner shadow match Apple's iOS 27 glass. Falls back to
/// `FakeGlass` automatically when Impeller/Flutter GPU are unavailable, or to a
/// clean opaque surface when [blurEnabled] is false.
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
    this.grouped = false,
    this.interactive = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Optional override for tinted glass (e.g. primary-tinted controls).
  /// When null, uses the pure neutral iOS 27 regular appearance.
  final Color? tint;
  final BorderRadius? borderRadius;
  final bool? blurEnabled;

  /// Kept for call-site compatibility; the renderer derives highlights from SDF.
  final bool highlight;

  /// Disable the drop shadow for surfaces that sit inside another material.
  final bool shadow;

  /// When true, uses `LiquidGlass.grouped` so this shape blends with siblings
  /// inside an ancestor [LiquidGlassBlendGroup] + [LiquidGlassLayer].
  final bool grouped;

  /// Adds `LiquidStretch` and `GlassGlow` touch feedback.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final dark = colors.isDark;
    final brightness = colors.brightness;
    final effectiveRadius = borderRadius?.topLeft.x ?? radius;
    final allowBlur = blurEnabled ?? theme.appearance.blurEnabled;
    final r = borderRadius ?? BorderRadius.all(Radius.circular(effectiveRadius));

    // Graceful fallback when blur/effects are disabled by the user.
    if (!allowBlur) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            side: BorderSide(
              color: colors.border.withValues(alpha: dark ? 0.45 : 0.7),
              width: 0.8,
            ),
            borderRadius: r,
          ),
          color: colors.surfaceElevated.withValues(
            alpha: GlassTokens.flat.tintOpacity(colors),
          ),
          shadows: shadow
              ? AppShadows.glass(
                  colors,
                  opacity: GlassTokens.flat.shadowOpacity(colors),
                  blurRadius: 16,
                  offsetY: 6,
                )
              : AppShadows.none,
        ),
        child: ClipRSuperellipse(
          borderRadius: r,
          child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ),
      );
    }

    final settings = LiquidGlassSettings.ios27Regular(brightness: brightness);
    final appearance = tint == null
        ? LiquidGlassAppearance.ios27Regular(brightness: brightness)
        : LiquidGlassAppearance.ios27Regular(
            brightness: brightness,
            tint: tint!.withValues(alpha: dark ? 0.28 : 0.18),
          );

    final shape = LiquidRoundedSuperellipse(borderRadius: effectiveRadius);
    final shadows = shadow ? _liquidGlassShadows : AppShadows.none;
    Widget body = Padding(padding: padding ?? EdgeInsets.zero, child: child);

    if (interactive) {
      body = GlassGlowLayer(
        child: GlassGlow(glowColor: const Color(0x29FFFFFF), child: body),
      );
    }

    final Widget glass = grouped
        ? LiquidGlass.grouped(
            shape: shape,
            appearance: appearance,
            shadows: shadows,
            child: body,
          )
        : LiquidGlass.auto(
            settings: settings,
            appearance: appearance,
            shape: shape,
            useBackdropGroup: BackdropGroup.of(context) != null,
            shadows: shadows,
            child: body,
          );

    if (interactive) {
      return LiquidStretch(child: glass);
    }
    return glass;
  }
}
