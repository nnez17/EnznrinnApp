import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/effects/glass_surfaces.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger, glass }

enum AppButtonSize { small, medium, large }

/// Design-system button. Press feedback is a scale + opacity animation driven
/// by [AnimationController] (no Material ink).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.title,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.disabled = false,
    this.icon,
    this.trailing,
    this.expand = false,
  });

  final String title;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool disabled;
  final IconData? icon;
  final Widget? trailing;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    lowerBound: 0,
    upperBound: 1,
  );

  bool get _enabled => !widget.disabled && !widget.loading;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) {
    if (!_enabled) return;
    if (pressed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Foreground for a filled button: white, not `surfaceElevated`. In dark
    // mode the elevated surface is near-black (#2C2C2E), which put black text
    // on a saturated fill.
    const onFill = Color(0xFFFFFFFF);
    final (bg, fg, border) = switch (widget.variant) {
      AppButtonVariant.primary => (colors.primary, onFill, null),
      AppButtonVariant.secondary => (colors.secondary, onFill, null),
      AppButtonVariant.outline => (
        const Color(0x00000000),
        colors.primary,
        colors.primary,
      ),
      AppButtonVariant.ghost => (const Color(0x00000000), colors.primary, null),
      AppButtonVariant.danger => (colors.error, onFill, null),
      AppButtonVariant.glass => (
        colors.surfaceElevated.withValues(alpha: 0.55),
        colors.textPrimary,
        colors.border,
      ),
    };

    final padding = switch (widget.size) {
      AppButtonSize.small => const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: 8,
      ),
      AppButtonSize.medium => const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: 13,
      ),
      AppButtonSize.large => const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: 17,
      ),
    };
    final fontSize = switch (widget.size) {
      AppButtonSize.small => 14.0,
      AppButtonSize.medium => 16.0,
      AppButtonSize.large => 17.0,
    };

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading)
          CupertinoActivityIndicator(color: fg, radius: 9)
        else ...[
          if (widget.icon != null) ...[
            Icon(widget.icon, size: fontSize + 3, color: fg),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(
                color: fg,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            widget.trailing!,
          ],
        ],
      ],
    );

    final decorated = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = reduceMotion ? 0.0 : _controller.value;
        return Transform.scale(
          scale: 1 - 0.02 * t,
          child: Opacity(opacity: 1 - 0.15 * t, child: child),
        );
      },
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.mediumAll,
          border: border == null ? null : Border.all(color: border, width: 1.4),
          boxShadow:
              (widget.variant == AppButtonVariant.primary ||
                  widget.variant == AppButtonVariant.danger)
              ? [
                  BoxShadow(
                    color: bg.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: content,
      ),
    );

    final useGlass =
        widget.variant == AppButtonVariant.glass && theme.usesGlassSurfaces;

    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _enabled ? widget.onPressed : null,
      child: useGlass
          ? AppSurface(radius: AppRadius.medium, glass: true, child: decorated)
          : decorated,
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.title,
      child: Opacity(
        opacity: _enabled ? 1 : 0.5,
        child: widget.expand
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}

@Preview(group: 'Design System', name: 'AppButton Variants')
Widget previewAppButtonVariants() => AppThemeScope(
      theme: AppTheme.resolve(AppThemeMode.light, AppAppearance.modernIOS),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            AppButton(title: 'Primary', onPressed: () {}),
            AppButton(
              title: 'Secondary',
              variant: AppButtonVariant.secondary,
              onPressed: () {},
            ),
            AppButton(
              title: 'Outline',
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),
            AppButton(
              title: 'Danger',
              variant: AppButtonVariant.danger,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
