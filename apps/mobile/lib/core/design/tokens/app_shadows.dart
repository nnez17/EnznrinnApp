import 'package:flutter/widgets.dart';

import 'package:enznrinn/core/design/tokens/app_colors.dart';

/// Centralized shadow tokens.
///
/// Modern iOS surfaces are intentionally shadowless — depth comes from
/// background contrast and hairline separators. Shadows are reserved for
/// genuinely floating elements (navigation bar, modal overlays) and glass.
abstract final class AppShadows {
  static const List<BoxShadow> none = [];

  /// Restrained shadow for floating navigation in Modern iOS.
  static List<BoxShadow> floatingNav(AppColors colors) => [
        BoxShadow(
          color: colors.shadow.withValues(alpha: colors.isDark ? 0.36 : 0.08),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  /// Elevation shadow for Liquid Glass and Regular Glass floating slabs.
  static List<BoxShadow> glass(
    AppColors colors, {
    required double opacity,
    double blurRadius = 24,
    double offsetY = 10,
  }) =>
      [
        BoxShadow(
          color: colors.shadow.withValues(alpha: opacity),
          blurRadius: blurRadius,
          offset: Offset(0, offsetY),
        ),
      ];
}
