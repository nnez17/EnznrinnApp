import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

/// Wraps [child] in a background blur when enabled.
///
/// Blur is the single most expensive effect in the app, so it is opt-in per
/// surface and skipped entirely when [enabled] is false (low-end devices,
/// reduced transparency, or a glass style used over a flat background).
class BlurEffect extends StatelessWidget {
  const BlurEffect({
    super.key,
    required this.sigma,
    required this.enabled,
    required this.child,
  });

  final double sigma;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled || sigma <= 0) return child;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );
  }
}
