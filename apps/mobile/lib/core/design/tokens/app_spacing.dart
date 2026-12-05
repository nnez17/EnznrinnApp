import 'package:flutter/widgets.dart';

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
  static const double navClearance = 112;
}

/// Corner radius scale (DESIGN.md §3.4).
abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 14;
  static const double large = 18;
  static const double xl = 24;
  static const double floating = 28;
  static const double pill = 999;

  static const BorderRadius smallAll = BorderRadius.all(Radius.circular(small));
  static const BorderRadius mediumAll = BorderRadius.all(Radius.circular(medium));
  static const BorderRadius largeAll = BorderRadius.all(Radius.circular(large));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius floatingAll =
      BorderRadius.all(Radius.circular(floating));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}
