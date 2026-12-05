import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/effects/liquid_glass_surface.dart';
import 'package:enznrinn/core/design/effects/regular_glass_surface.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

export 'package:enznrinn/core/design/effects/liquid_glass_surface.dart';
export 'package:enznrinn/core/design/effects/regular_glass_surface.dart';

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
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  /// When false, paints an elevated solid surface (Modern iOS).
  final bool glass;
  final Color? tint;

  /// List rows and repeated surfaces disable blur: the tint still reads as
  /// glass, but the compositor does not blur once per row.
  final bool blur;
  final bool shadow;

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
        shadow: shadow,
        child: child,
      ),
      AppAppearance.regularGlass => RegularGlassSurface(
        radius: radius,
        padding: padding,
        blurEnabled: blur ? null : false,
        shadow: shadow,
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

/// Modern iOS surface: flat, clean, shadowless, relying on background contrast
/// and hairline separation rather than drop shadows.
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
                ? colors.border.withValues(alpha: 0.45)
                : colors.separator.withValues(alpha: 0.65),
            width: 0.5,
          ),
          borderRadius: r,
        ),
        color: colors.surfaceElevated,
      ),
      child: ClipRSuperellipse(
        borderRadius: r,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}
