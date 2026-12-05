import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/user_style.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    this.onLongPress,
  });

  final Transaction transaction;
  final VoidCallback? onLongPress;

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
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(userIcon(user), size: 15, color: accent),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.note.isEmpty
                        ? (isIncome ? 'Pemasukan' : 'Pengeluaran')
                        : transaction.note,
                    style: AppTypography.callout.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      if (user != null) ...[
                        Text(
                          user.label,
                          style: AppTypography.caption.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' · ',
                          style: AppTypography.caption
                              .copyWith(color: colors.textTertiary),
                        ),
                      ],
                      Text(
                        formatDate(transaction.date),
                        style: AppTypography.caption
                            .copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'}${formatCurrency(transaction.amount)}',
                  style: AppTypography.callout.copyWith(
                    color: amountColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Saldo: ${formatCurrency(transaction.balance)}',
                  style: AppTypography.caption
                      .copyWith(color: colors.textTertiary, fontSize: 10.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
