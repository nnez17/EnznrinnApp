import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_shadows.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';

/// Regular Glass — conventional glassmorphism: controlled blur, subtle
/// translucent surface, thin border, and soft shadow.
///
/// Intentionally simpler and calmer than [LiquidGlassSurface] — no refraction,
/// no specular rim, and no dynamic edge highlights.
class RegularGlassSurface extends StatelessWidget {
  const RegularGlassSurface({
    super.key,
    required this.child,
    this.radius = AppRadius.large,
    this.padding,
    this.borderRadius,
    this.blurEnabled,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final bool? blurEnabled;
  final bool shadow;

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
          side: BorderSide(color: rimColor, width: 0.8),
          borderRadius: r,
        ),
        color: tintColor,
        shadows: shadow
            ? AppShadows.glass(
                colors,
                opacity: glass.shadowOpacity(colors),
                blurRadius: 16,
                offsetY: 6,
              )
            : AppShadows.none,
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
