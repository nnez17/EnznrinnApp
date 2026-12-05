import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/tokens/user_style.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

/// One ledger row: who, what, when on the left; amount and running balance on
/// the right.
///
/// Every text is width-constrained: the previous version laid the meta row and
/// the amount column out at their natural size, so a long note or a wide date
/// overflowed the row on narrow screens.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    this.onLongPress,
    this.showBalance = true,
  });

  final Transaction transaction;
  final VoidCallback? onLongPress;

  /// The running balance under the amount is redundant inside a single-day
  /// group, so callers can drop it.
  final bool showBalance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final isIncome = transaction.type.isIncome;
    final amountColor = isIncome ? colors.income : colors.expense;
    final user = transaction.user;
    final accent = user == null ? colors.textTertiary : userColor(user);

    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            if (user != null) ...[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.soft(accent),
                  shape: BoxShape.circle,
                ),
                child: Icon(userIcon(user), size: 15, color: accent),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
            ],
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.note.isEmpty
                        ? (isIncome ? 'Pemasukan' : 'Pengeluaran')
                        : transaction.note,
                    style: AppTypography.callout.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (user != null)
                        Flexible(
                          child: Text(
                            user.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (user != null)
                        Text(
                          ' · ',
                          style: AppTypography.caption.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      Flexible(
                        child: Text(
                          formatDate(transaction.date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // The amount block is sized against the ROW, not the screen. A
            // screen-relative cap left almost no room for the note on a narrow
            // list and still let the running balance run into the date.
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${isIncome ? '+' : '-'}'
                      '${formatCurrency(transaction.amount)}',
                      style: AppTypography.callout.copyWith(
                        color: amountColor,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (showBalance) ...[
                    const SizedBox(height: 1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Saldo ${formatCurrency(transaction.balance)}',
                        maxLines: 1,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _sample = Transaction(
  id: '1',
  user: UserName.noval,
  type: TransactionType.income,
  amount: 1500000,
  note: 'Gaji bulanan',
  date: DateTime(2026, 12, 1, 9),
  balance: 4250000,
);

@Preview(group: 'Savings', name: 'TransactionRow (Light)')
Widget previewTransactionRowLight() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.light, AppAppearance.modernIOS),
  child: SizedBox(width: 390, child: TransactionRow(transaction: _sample)),
);

@Preview(group: 'Savings', name: 'TransactionRow (Dark)')
Widget previewTransactionRowDark() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.dark, AppAppearance.modernIOS),
  child: ColoredBox(
    color: const Color(0xFF000000),
    child: SizedBox(width: 390, child: TransactionRow(transaction: _sample)),
  ),
);
