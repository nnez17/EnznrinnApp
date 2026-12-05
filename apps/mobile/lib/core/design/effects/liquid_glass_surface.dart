import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_shadows.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Liquid Glass — iOS-27-style translucent material powered by
/// `liquid_glass_renderer`.
///
/// Renders real refraction, frost, directional highlights, and bevels where
/// Impeller + Flutter GPU are available, and uses the package's `FakeGlass`
/// fallback otherwise. When blur is disabled by the user (`blurEnabled == false`),
/// it falls back to a clean, readable opaque surface.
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
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Optional override for tinted glass (e.g. primary-tinted controls).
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

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final glass = theme.glass;
    final brightness = colors.brightness;
    final dark = colors.isDark;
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

    final tintAmount = glass.tintOpacity(colors).clamp(0.0, 1.0);
    final settings = LiquidGlassSettings.ios27Regular(
      brightness: brightness,
      tintAmount: tintAmount,
    );

    final accentTint = tint ?? colors.primary;
    final appearance = LiquidGlassAppearance.ios27Regular(
      brightness: brightness,
      tint: accentTint.withValues(alpha: dark ? 0.16 : 0.08),
    );

    final shape = LiquidRoundedSuperellipse(borderRadius: effectiveRadius);
    final shadows = shadow
        ? AppShadows.glass(
            colors,
            opacity: glass.shadowOpacity(colors),
            blurRadius: dark ? 30 : 24,
            offsetY: dark ? 14 : 10,
          )
        : AppShadows.none;
    final body = Padding(padding: padding ?? EdgeInsets.zero, child: child);

    if (grouped) {
      return LiquidGlass.grouped(
        shape: shape,
        appearance: appearance,
        shadows: shadows,
        child: body,
      );
    }

    return LiquidGlass.auto(
      settings: settings,
      appearance: appearance,
      shape: shape,
      shadows: shadows,
      child: body,
    );
  }
}
