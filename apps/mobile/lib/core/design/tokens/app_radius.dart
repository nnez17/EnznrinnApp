import 'package:flutter/widgets.dart';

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
