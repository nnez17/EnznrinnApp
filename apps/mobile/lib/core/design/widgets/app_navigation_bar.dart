import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/effects/liquid_glass_surface.dart';
import 'package:enznrinn/core/design/effects/regular_glass_surface.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_shadows.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

class _Destination {
  const _Destination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

const List<_Destination> _destinations = [
  _Destination(
    icon: CupertinoIcons.bag,
    activeIcon: CupertinoIcons.bag_fill,
    label: 'Tabungan',
  ),
  _Destination(
    icon: CupertinoIcons.gift,
    activeIcon: CupertinoIcons.gift_fill,
    label: 'Wishlist',
  ),
  _Destination(
    icon: CupertinoIcons.book,
    activeIcon: CupertinoIcons.book_fill,
    label: 'Diary',
  ),
  _Destination(
    icon: CupertinoIcons.drop,
    activeIcon: CupertinoIcons.drop_fill,
    label: 'Siklus',
  ),
  _Destination(
    icon: CupertinoIcons.gear,
    activeIcon: CupertinoIcons.gear_solid,
    label: 'Pengaturan',
  ),
];

/// Floating bottom navigation (DESIGN.md §5).
///
/// Each appearance uses its own dedicated surface treatment:
/// - Modern iOS: clean solid elevated capsule with hairline border & minimal elevation.
/// - Liquid Glass: genuine `liquid_glass_renderer` capsule with `LiquidGlassBlendGroup`.
/// - Regular Glass: conventional `RegularGlassSurface` translucent capsule.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dark = colors.isDark;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final isRegular = theme.style == AppAppearance.regularGlass;

    final inner = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / _destinations.length;
          return SizedBox(
            height: 48,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: itemWidth * currentIndex + itemWidth * 0.10,
                  top: 2,
                  width: itemWidth * 0.80,
                  height: 44,
                  child: _SelectionPill(
                    accent: colors.primary,
                    isLiquid: isLiquid,
                    dark: dark,
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < _destinations.length; i++)
                      Expanded(
                        child: _NavItem(
                          destination: _destinations[i],
                          selected: i == currentIndex,
                          onTap: () => onSelect(i),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    final Widget bar;
    if (isLiquid) {
      bar = theme.appearance.blurEnabled
          ? LiquidGlassLayer(
              settings: LiquidGlassSettings.ios27Regular(
                brightness: colors.brightness,
                tintAmount: theme.glass.tintOpacity(colors).clamp(0.0, 1.0),
              ),
              child: LiquidGlassBlendGroup(
                blend: 16,
                child: LiquidGlassSurface(
                  radius: AppRadius.floating,
                  grouped: true,
                  child: inner,
                ),
              ),
            )
          : LiquidGlassSurface(
              radius: AppRadius.floating,
              blurEnabled: false,
              child: inner,
            );
    } else if (isRegular) {
      bar = RegularGlassSurface(
        radius: AppRadius.floating,
        child: inner,
      );
    } else {
      final radius = BorderRadius.circular(AppRadius.floating);
      bar = DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            side: BorderSide(
              color: dark
                  ? colors.border.withValues(alpha: 0.55)
                  : colors.separator.withValues(alpha: 0.75),
              width: 0.5,
            ),
            borderRadius: radius,
          ),
          color: colors.surfaceElevated,
          shadows: AppShadows.floatingNav(colors),
        ),
        child: ClipRSuperellipse(borderRadius: radius, child: inner),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        bottomInset > 0 ? bottomInset - 4 : AppSpacing.md,
      ),
      child: bar,
    );
  }
}

class _SelectionPill extends StatelessWidget {
  const _SelectionPill({
    required this.accent,
    required this.isLiquid,
    required this.dark,
  });

  final Color accent;
  final bool isLiquid;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          side: isLiquid
              ? BorderSide(
                  color: accent.withValues(alpha: dark ? 0.35 : 0.22),
                  width: 0.6,
                )
              : BorderSide.none,
          borderRadius: AppRadius.mediumAll,
        ),
        color: accent.withValues(
          alpha: isLiquid
              ? (dark ? 0.22 : 0.14)
              : (dark ? 0.18 : 0.10),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = colors.primary;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: duration,
              curve: Curves.easeOutCubic,
              scale: selected ? 1.05 : 1,
              child: Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 21,
                color: selected ? accent : colors.tabInactive,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontFamily: 'SFProRounded',
                fontSize: 9.5,
                height: 1.1,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? accent : colors.tabInactive,
              ),
              child: Text(destination.label),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sliver spacer sized to clear the floating navigation bar.
class NavBarClearance extends StatelessWidget {
  const NavBarClearance({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(
      height:
          AppSpacing.navClearance -
          AppSpacing.screen +
          MediaQuery.paddingOf(context).bottom,
    ),
  );
}
