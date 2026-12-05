import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

/// Savings balance hero. Uses the theme primary as the surface so it stays
/// correct across Light/Dark/Kharin without hardcoded colors.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance});

  final Balance balance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final onPrimary = colors.isDark ? const Color(0xFF0B0B0C) : const Color(0xFFFFFFFF);
    final muted = onPrimary.withValues(alpha: 0.72);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: AppRadius.floatingAll,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.32),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative diffusion circles (cheap: painted, no blur filter).
          Positioned(
            right: -28,
            top: -60,
            child: _Orb(size: 170, opacity: 0.10, color: onPrimary),
          ),
          Positioned(
            left: -50,
            bottom: -80,
            child: _Orb(size: 220, opacity: 0.07, color: onPrimary),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: onPrimary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      CupertinoIcons.bag,
                      size: 15,
                      color: onPrimary.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Total Tabungan',
                    style: AppTypography.subheadline.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: onPrimary.withValues(alpha: 0.18),
                      borderRadius: AppRadius.smallAll,
                    ),
                    child: Text(
                      'IDR',
                      style: AppTypography.caption.copyWith(
                        color: onPrimary.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatCurrency(balance.current),
                  style: AppTypography.display.copyWith(
                    color: onPrimary,
                    fontSize: 42,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                height: 1,
                color: onPrimary.withValues(alpha: 0.16),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _BalanceStat(
                      icon: CupertinoIcons.arrow_down_circle,
                      label: 'Pemasukan Hari Ini',
                      amount: balance.todayIncome,
                      accent: colors.success,
                      onPrimary: onPrimary,
                      muted: muted,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                    color: onPrimary.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _BalanceStat(
                      icon: CupertinoIcons.arrow_up_circle,
                      label: 'Pengeluaran Hari Ini',
                      amount: balance.todayExpense,
                      accent: colors.error,
                      onPrimary: onPrimary,
                      muted: muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  const _BalanceStat({
    required this.icon,
    required this.label,
    required this.amount,
    required this.accent,
    required this.onPrimary,
    required this.muted,
  });

  final IconData icon;
  final String label;
  final int amount;
  final Color accent;
  final Color onPrimary;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    // Success/warning tokens can be very light (Kharin success) — lift them
    // toward white so the value stays legible on the primary surface.
    final valueColor = Color.lerp(accent, onPrimary, 0.35) ?? accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: valueColor),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(color: muted, fontSize: 10.5),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatCurrency(amount),
            style: AppTypography.callout.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.opacity, required this.color});

  final double size;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        ),
      );
}

const _sampleBalance = Balance(
  current: 4250000,
  totalIncome: 6500000,
  totalExpense: 2250000,
  todayIncome: 250000,
  todayExpense: 75000,
);

@Preview(group: 'Savings', name: 'BalanceCard (Light)')
Widget previewBalanceCardLight() => AppThemeScope(
      theme: AppTheme.resolve(AppThemeMode.light, AppAppearance.modernIOS),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
      ),
    );

@Preview(group: 'Savings', name: 'BalanceCard (Kharin)')
Widget previewBalanceCardKharin() => AppThemeScope(
      theme: AppTheme.resolve(AppThemeMode.kharin, AppAppearance.modernIOS),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
      ),
    );
