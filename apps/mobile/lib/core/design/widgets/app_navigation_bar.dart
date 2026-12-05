import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';


import 'package:enznrinn/core/design/styles/app_theme.dart';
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
/// Modern iOS: elevated solid surface. Liquid Glass: blurred translucent bar
/// with edge highlight. Regular Glass: plain blurred bar, no reflection.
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final blurEnabled = theme.appearance.blurEnabled;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final isGlass = theme.usesGlassSurfaces;

    final radius = BorderRadius.circular(AppRadius.floating);

    Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: radius,
        color: isGlass
            ? colors.glassTint.withValues(alpha: theme.glass.tintOpacity(colors))
            : colors.surfaceElevated,
        border: isGlass
            ? Border.all(
                color: colors.glassBorder
                    .withValues(alpha: theme.glass.borderOpacity(colors)),
                width: 0.8,
              )
            : Border.all(color: colors.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(
              alpha: isGlass ? theme.glass.shadowOpacity(colors) : 0.10,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
        gradient: isLiquid
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.glassHighlight
                      .withValues(alpha: theme.glass.highlightOpacity * 0.6),
                  const Color(0x00000000),
                ],
                stops: const [0, 0.6],
              )
            : null,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _destinations.length; i++)
            Expanded(
              child: _NavItem(
                destination: _destinations[i],
                selected: i == currentIndex,
                isLiquid: isLiquid,
                reduceMotion: reduceMotion,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );

    if (isGlass && blurEnabled) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: theme.glass.blurSigma,
            sigmaY: theme.glass.blurSigma,
          ),
          child: content,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        bottomInset > 0 ? bottomInset - 4 : AppSpacing.md,
      ),
      child: content,
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.isLiquid,
    required this.reduceMotion,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final bool isLiquid;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = colors.primary;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedOpacity(
                duration: duration,
                curve: Curves.easeOutCubic,
                opacity: selected ? 1 : 0,
                child: Container(
                  width: 46,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isLiquid ? 0.20 : 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: isLiquid
                        ? Border.all(
                            color: accent.withValues(alpha: 0.25),
                            width: 0.8,
                          )
                        : null,
                  ),
                ),
              ),
              AnimatedScale(
                duration: duration,
                curve: Curves.easeOutCubic,
                scale: selected ? 1.06 : 1,
                child: Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 23,
                  color: selected ? accent : colors.tabInactive,
                ),
              ),
            ],
          ),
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
          height: AppSpacing.navClearance -
              AppSpacing.screen +
              MediaQuery.paddingOf(context).bottom,
        ),
      );
}
