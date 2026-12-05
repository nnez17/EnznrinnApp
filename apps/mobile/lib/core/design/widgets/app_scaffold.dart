import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';

/// Screen background behind every screen.
///
/// Solid theme background (`colors.background`) with no decorative gradients.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({super.key, required this.child, this.intensity = 1});

  final Widget child;
  final double intensity;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.colors.background, child: child);
}

/// Screen background + ambient light. Feature screens own their scroll view and
/// pass their slivers; this widget only paints what is behind them.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AmbientBackdrop(child: child);
}

/// Standard scroll container: bouncy physics, optional pull-to-refresh,
/// horizontal screen padding and bottom navigation clearance.
///
/// Children are box widgets laid out by a `SliverList` — not slivers. A sliver
/// passed here (the dashboard once passed a `SliverGap`) throws at paint time,
/// which is what broke the "Transaksi Terbaru" section.
class AppScrollView extends StatelessWidget {
  const AppScrollView({
    super.key,
    required this.slivers,
    this.onRefresh,
    this.padding = true,
    this.topInset = true,
  });

  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;
  final bool padding;
  final bool topInset;

  @override
  Widget build(BuildContext context) {
    final insets = context.screenPadding;
    final horizontal = padding ? insets.left : 0.0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        if (topInset) SliverPadding(padding: EdgeInsets.only(top: insets.top)),
        if (onRefresh != null)
          CupertinoSliverRefreshControl(
            onRefresh: onRefresh!,
            builder: (context, mode, pulled, trigger, extent) =>
                mode == RefreshIndicatorMode.inactive
                ? const SizedBox.shrink()
                : const Center(child: CupertinoActivityIndicator()),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          sliver: SliverList.list(children: slivers),
        ),
        SliverPadding(padding: EdgeInsets.only(bottom: insets.bottom)),
      ],
    );
  }
}

/// Standard header: optional back button, title, subtitle and trailing action.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.action,
    this.compact = false,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.base),
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? action;
  final bool compact;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null) ...[
            HeaderIconButton(
              icon: CupertinoIcons.chevron_back,
              semanticLabel: 'Kembali',
              onPressed: onBack!,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: compact ? theme.title1 : theme.largeTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: theme.subheadline),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: AppSpacing.sm),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Circular icon button used in headers and floating actions.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.filled = false,
    this.color,
    this.size = 40,
    this.iconSize = 22,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool filled;
  final Color? color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = color ?? colors.primary;
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        width: size,
        height: size,
        child: filled
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: iconSize, color: colors.onPrimary),
              )
            : Icon(icon, size: iconSize, color: accent),
      ),
    );
    return Semantics(label: semanticLabel, button: true, child: button);
  }
}

/// Section label used above grouped rows.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppTypography.labelSmall.copyWith(
                color: context.colors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Grouped settings-style container: one surface, hairline row separators.
class AppGroupedSurface extends StatelessWidget {
  const AppGroupedSurface({
    super.key,
    required this.children,
    this.glass,
    this.radius = AppRadius.medium,
    this.blur = true,
  });

  final List<Widget> children;
  final bool? glass;
  final double radius;

  /// Repeated rows can skip the blur; the tint alone still reads as glass.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final useGlass = glass ?? context.usesGlass;
    return AppSurface(
      radius: radius,
      glass: useGlass,
      blur: blur,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Container(height: 0.5, color: context.colors.separator),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Generic empty state used by every list.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.compact = false,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool compact;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: compact ? AppSpacing.xl : 48,
        horizontal: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.soft(colors.primary, alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: colors.primary),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(title, style: theme.headline, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: theme.subheadline.copyWith(color: colors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.base),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Small pill used for filters and metadata.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.icon,
    this.color,
    this.onTap,
  });

  final String label;
  final bool selected;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = color ?? colors.primary;
    final fg = selected ? accent : colors.textSecondary;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Semantics(
      selected: selected,
      button: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.soft(accent, alpha: 0.14) : null,
            borderRadius: AppRadius.pillAll,
            border: Border.all(
              color: selected ? accent : colors.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTypography.label.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hairline divider matching the theme.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) => Container(
    height: 0.5,
    margin: EdgeInsets.only(left: indent),
    color: context.colors.separator,
  );
}

/// Row icon bubble (e.g. settings rows).
class AppIconBubble extends StatelessWidget {
  const AppIconBubble({
    super.key,
    required this.icon,
    this.color,
    this.size = 32,
  });

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = color ?? colors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.soft(accent, alpha: 0.14),
        borderRadius: BorderRadius.all(Radius.circular(size * 0.32)),
      ),
      child: Icon(icon, size: size * 0.54, color: accent),
    );
  }
}
