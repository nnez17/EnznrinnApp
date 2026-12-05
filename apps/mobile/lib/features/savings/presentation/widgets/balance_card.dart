import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

/// Savings balance hero.
///
/// Clean Apple-Wallet-inspired hierarchy: in Modern iOS it sits on a crisp,
/// shadowless elevated surface; in glass modes it adopts the active glass
/// material without decorative orbs or heavy drop shadows.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance});

  final Balance balance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = colors.primary;

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors.soft(accent, alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.bag_fill,
                  size: 14,
                  color: accent,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Total Tabungan',
                style: AppTypography.subheadline.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.soft(accent, alpha: 0.12),
                  borderRadius: AppRadius.smallAll,
                ),
                child: Text(
                  'IDR',
                  style: AppTypography.caption.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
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
              style: AppTypography.display.tabular.copyWith(
                color: colors.textPrimary,
                fontSize: 38,
                letterSpacing: -1.2,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Container(height: 0.5, color: colors.separator),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _BalanceStat(
                  icon: CupertinoIcons.arrow_down_circle_fill,
                  label: 'Pemasukan Hari Ini',
                  amount: balance.todayIncome,
                  color: colors.readable(colors.income),
                ),
              ),
              Container(
                width: 0.5,
                height: 36,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                ),
                color: colors.separator,
              ),
              Expanded(
                child: _BalanceStat(
                  icon: CupertinoIcons.arrow_up_circle_fill,
                  label: 'Pengeluaran Hari Ini',
                  amount: balance.todayExpense,
                  color: colors.readable(colors.expense),
                ),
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
    required this.color,
  });

  final IconData icon;
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatCurrency(amount),
            style: AppTypography.callout.tabular.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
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

@Preview(group: 'Savings', name: 'BalanceCard (Dark)')
Widget previewBalanceCardDark() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.dark, AppAppearance.modernIOS),
  child: const ColoredBox(
    color: Color(0xFF000000),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
    ),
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
