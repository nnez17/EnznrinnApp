import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';

/// Shimmer skeleton used for first-load placeholders.
///
/// A single [AnimationController] drives every descendant through
/// [SkeletonScope], so a screen full of placeholders costs one ticker, not one
/// per box. The sweep is a translated gradient — no blur, no shader.
class SkeletonScope extends StatefulWidget {
  const SkeletonScope({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonScope> createState() => _SkeletonScopeState();
}

class _SkeletonScopeState extends State<SkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the platform's reduce-motion switch: a static placeholder is
    // still a clear "loading" signal without movement.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _SkeletonAnimation(animation: _controller, child: widget.child);
}

class _SkeletonAnimation extends InheritedWidget {
  const _SkeletonAnimation({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_SkeletonAnimation old) => old.animation != animation;
}

/// One placeholder block. Reads the shared sweep from [SkeletonScope].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.small,
    this.shape = BoxShape.rectangle,
  });

  /// Circle placeholder (avatars, icon bubbles).
  const SkeletonBox.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = 0,
      shape = BoxShape.circle;

  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final animation = context
        .dependOnInheritedWidgetOfExactType<_SkeletonAnimation>()
        ?.animation;
    final base = colors.textPrimary.withValues(alpha: colors.isDark ? 0.07 : 0.05);
    final sheen = colors.textPrimary.withValues(
      alpha: colors.isDark ? 0.14 : 0.11,
    );

    Widget box(double t) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(-1.6 + 3.2 * t, -0.4),
          end: Alignment(-0.6 + 3.2 * t, 0.4),
          colors: [base, sheen, base],
          stops: const [0.1, 0.5, 0.9],
        ),
      ),
    );

    if (animation == null) return box(0.5);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => box(animation.value),
    );
  }
}

/// A stack of text-line placeholders.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({
    super.key,
    this.lines = 2,
    this.lineHeight = 11,
    this.spacing = 7,
    this.lastLineFraction = 0.55,
  });

  final int lines;
  final double lineHeight;
  final double spacing;
  final double lastLineFraction;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : 200.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            SkeletonBox(
              width: i == lines - 1 && lines > 1
                  ? width * lastLineFraction
                  : width,
              height: lineHeight,
              radius: lineHeight / 2,
            ),
          ],
        ],
      );
    },
  );
}

/// Fades content in when it first appears. Used for data that arrives after a
/// skeleton, so the swap is not a hard cut.
class AppFadeIn extends StatefulWidget {
  const AppFadeIn({super.key, required this.child, this.duration = 260});

  final Widget child;
  final int duration;

  @override
  State<AppFadeIn> createState() => _AppFadeInState();
}

class _AppFadeInState extends State<AppFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.duration),
  )..forward();

  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(_curved),
        child: widget.child,
      ),
    );
  }
}
