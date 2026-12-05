import 'package:flutter/widgets.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/effects/blur_effect.dart';

/// Liquid Glass — translucent layered material with edge reflections.
///
/// Distinct from [RegularGlassSurface]: this one composites a refraction
/// gradient, a bright top-edge highlight and a soft bottom reflection.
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
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Optional override for tinted glass (e.g. primary-tinted controls).
  final Color? tint;
  final BorderRadius? borderRadius;
  final bool? blurEnabled;

  /// Disable the refraction layer for small chips where it would be noise.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final glass = theme.glass;
    final r = borderRadius ?? BorderRadius.all(Radius.circular(radius));
    final allowBlur = blurEnabled ?? theme.appearance.blurEnabled;
    final baseTint = tint ?? colors.glassTint;
    final tintColor = baseTint.withValues(alpha: glass.tintOpacity(colors));
    final borderColor =
        colors.glassBorder.withValues(alpha: glass.borderOpacity(colors));

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        color: tintColor,
        border: Border.all(color: borderColor, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: glass.shadowOpacity(colors)),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.glassHighlight
                .withValues(alpha: glass.highlightOpacity * 0.7),
            tintColor,
            tintColor,
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (highlight && glass.highlightOpacity > 0) ...[
              // Top-edge reflection.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.glassHighlight
                            .withValues(alpha: glass.highlightOpacity * 0.2),
                        colors.glassHighlight
                            .withValues(alpha: glass.highlightOpacity),
                        colors.glassHighlight
                            .withValues(alpha: glass.highlightOpacity * 0.2),
                      ],
                    ),
                  ),
                ),
              ),
              // Diagonal light diffusion.
              Positioned(
                top: -40,
                right: -40,
                width: 140,
                height: 140,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colors.glassHighlight
                              .withValues(alpha: glass.highlightOpacity * 0.5),
                          colors.glassHighlight.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ],
        ),
      ),
    );

    surface = BlurEffect(
      sigma: glass.blurSigma,
      enabled: allowBlur,
      child: surface,
    );

    // Clip the blurred backdrop to the rounded shape.
    return ClipRRect(borderRadius: r, child: surface);
  }
}

/// Regular Glass — flat glassmorphism: tint, single blur, thin border.
///
/// No refraction gradient, no dynamic highlights; cheaper than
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
    final borderColor =
        colors.glassBorder.withValues(alpha: glass.borderOpacity(colors));

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        color: tintColor,
        border: Border.all(color: borderColor, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: glass.shadowOpacity(colors)),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );

    return ClipRRect(
      borderRadius: r,
      child: BlurEffect(
        sigma: glass.blurSigma,
        enabled: allowBlur,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        color: colors.surfaceElevated,
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}
