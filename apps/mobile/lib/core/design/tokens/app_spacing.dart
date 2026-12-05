export 'package:enznrinn/core/design/tokens/app_radius.dart';

/// 4-point spacing scale (DESIGN.md §3.3).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  /// Recommended screen horizontal padding.
  static const double screen = 20;

  /// Bottom inset so floating navigation never covers content.
  static const double navClearance = 108;
}
