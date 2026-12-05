import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/user_style.dart';
import 'package:enznrinn/core/design/widgets/app_action_sheet.dart';
import 'package:enznrinn/core/design/widgets/app_button.dart';
import 'package:enznrinn/core/design/widgets/app_scaffold.dart';
import 'package:enznrinn/core/design/widgets/app_skeleton.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/savings/presentation/widgets/transaction_row.dart';

enum _TypeFilter {
  all('Semua', null),
  income('Masuk', 'income'),
  expense('Keluar', 'expense');

  const _TypeFilter(this.label, this.wire);
  final String label;
  final String? wire;
}

class SavingsHistoryScreen extends ConsumerStatefulWidget {
  const SavingsHistoryScreen({super.key});

  @override
  ConsumerState<SavingsHistoryScreen> createState() =>
      _SavingsHistoryScreenState();
}

class _SavingsHistoryScreenState extends ConsumerState<SavingsHistoryScreen> {
  _TypeFilter _type = _TypeFilter.all;
  UserName? _user;


  Future<void> _confirmDelete(Transaction tx) async {
    await showAppActionSheet(
      context,
      title: 'Hapus Transaksi',
      message: 'Yakin ingin menghapus transaksi ini?',
      actions: [
        AppSheetAction(
          label: 'Hapus',
          destructive: true,
          onPressed: () => ref.read(savingsProvider.notifier).deleteTransaction(tx.id),
        ),
        const AppSheetAction(label: 'Batal', onPressed: _noop, cancel: true),
      ],
    );
  }

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final history = ref.watch(historyProvider((
      type: _type.wire,
      user: _user?.label,
    )));

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          AppHeader(
            title: 'Riwayat',
            subtitle: 'Semua transaksi',
            compact: true,
            onBack: () => context.pop(),
          ),
          if (history.hasValue)
            _SummaryStrip(
              income: history.value!.summary.income,
              expense: history.value!.summary.expense,
              balance: history.value!.summary.balance,
            )
          else
            const _SummarySkeleton(),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (final filter in _TypeFilter.values) ...[
                  AppChip(
                    label: filter.label,
                    selected: _type == filter,
                    onTap: () => setState(() => _type = filter),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  color: colors.separator,
                ),
                AppChip(
                  label: 'Semua user',
                  selected: _user == null,
                  onTap: () => setState(() => _user = null),
                ),
                for (final user in UserName.values) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: user.label,
                    selected: _user == user,
                    color: userColor(user),
                    icon: userIcon(user),
                    onTap: () => setState(() => _user = user),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (history.isLoading)
            const _HistorySkeleton()
          else if (history.hasError)
            AppSurface(
              radius: AppRadius.large,
              child: AppEmptyState(
                icon: CupertinoIcons.exclamationmark_triangle,
                title: 'Gagal memuat riwayat',
                message: '${history.error}',
                action: AppButton(
                  title: 'Coba lagi',
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.small,
                  onPressed: () => ref.invalidate(historyProvider),
                ),
              ),
            )
          else if (history.value!.items.isEmpty)
            const AppSurface(
              radius: AppRadius.large,
              child: AppEmptyState(
                icon: CupertinoIcons.search_circle,
                title: 'Tidak ada transaksi',
                message: 'Coba ubah filter atau tambah transaksi baru.',
                compact: true,
              ),
            )
          else
            AppFadeIn(
              child: AppGroupedSurface(
                radius: AppRadius.large,
                blur: false,
                children: [
                  for (final (i, tx) in history.value!.items.indexed) ...[
                    if (i > 0)
                      Padding(
                        padding: EdgeInsets.only(
                          left: tx.user != null
                              ? AppSpacing.base + 42
                              : AppSpacing.base,
                        ),
                        child: Container(
                          height: 0.5,
                          color: colors.separator,
                        ),
                      ),
                    TransactionRow(
                      transaction: tx,
                      onLongPress: () => _confirmDelete(tx),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.income,
    required this.expense,
    required this.balance,
  });

  final int income;
  final int expense;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    Widget cell(String label, String value, Color color) => Expanded(
          child: Column(
            children: [
              Text(label, style: theme.caption),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: AppTypography.callout.tabular.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );

    return AppSurface(
      glass: context.usesGlass,
      blur: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          cell('Pemasukan', formatCurrency(income), colors.readable(colors.success)),
          Container(width: 0.5, height: 28, color: colors.separator),
          cell('Pengeluaran', formatCurrency(expense), colors.readable(colors.error)),
          Container(width: 0.5, height: 28, color: colors.separator),
          cell('Saldo', formatCurrency(balance), colors.textPrimary),
        ],
      ),
    );
  }
}

/// Placeholder rows that mirror a transaction row, so the list does not jump
/// when the page lands.
class _HistorySkeleton extends StatelessWidget {
  const _HistorySkeleton();

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: Column(
      children: [
        for (var i = 0; i < 6; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.base),
          const Row(
            children: [
              SkeletonBox.circle(size: 30),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 140, height: 12, radius: 6),
                    SizedBox(height: 6),
                    SkeletonBox(width: 86, height: 10, radius: 5),
                  ],
                ),
              ),
              SkeletonBox(width: 78, height: 14, radius: 6),
            ],
          ),
        ],
      ],
    ),
  );
}

class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: AppSurface(
      radius: AppRadius.large,
      blur: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            const Expanded(
              child: Column(
                children: [
                  SkeletonBox(width: 54, height: 9, radius: 5),
                  SizedBox(height: 7),
                  SkeletonBox(width: 72, height: 13, radius: 6),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
