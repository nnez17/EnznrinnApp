import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:enznrinn/app/app.dart';
import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/user_style.dart';
import 'package:enznrinn/core/design/widgets/app_button.dart';
import 'package:enznrinn/core/design/widgets/app_modal_sheet.dart';
import 'package:enznrinn/core/design/widgets/app_scaffold.dart';
import 'package:enznrinn/core/design/widgets/app_text_field.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/savings/presentation/widgets/balance_card.dart';
import 'package:enznrinn/features/savings/presentation/widgets/transaction_row.dart';

class SavingsDashboardScreen extends ConsumerStatefulWidget {
  const SavingsDashboardScreen({super.key});

  @override
  ConsumerState<SavingsDashboardScreen> createState() =>
      _SavingsDashboardScreenState();
}

class _SavingsDashboardScreenState
    extends ConsumerState<SavingsDashboardScreen> {
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    // First load after the first frame so the provider write does not happen
    // during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(savingsProvider.notifier).sync();
    });
  }

  Future<void> _sync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    await ref.read(savingsProvider.notifier).sync();
    if (mounted) setState(() => _syncing = false);
  }

  Future<void> _openTransactionSheet(TransactionType type) async {
    final savings = ref.read(savingsProvider);
    final result = await showAppModalSheet<String>(
      context,
      builder: (_) => TransactionSheet(
        type: type,
        currentBalance: savings.balance.current,
        initialUser: ref.read(appSettingsProvider).currentUser,
      ),
    );
    if (result != null && mounted) {
      // The sheet already validated; surface server-side rejections.
      await _sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final savings = ref.watch(savingsProvider);
    final settings = ref.watch(appSettingsProvider);
    final recent = savings.transactions.take(10).toList(growable: false);

    return AppScaffold(
      child: AppScrollView(
        onRefresh: _sync,
        slivers: [
          AppHeader(
            title: 'Tabungan',
            subtitle: 'Pantau keuanganmu',
            action: SyncButton(isSyncing: _syncing, onPressed: _sync),
          ),
          Row(
            children: [
              Expanded(
                child: _ShortcutTile(
                  icon: CupertinoIcons.clock,
                  label: 'Riwayat',
                  onTap: () => context.push(AppRoutes.savingsHistory),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: _ShortcutTile(
                  icon: CupertinoIcons.flag,
                  label: 'Target',
                  onTap: () => context.push(AppRoutes.savingsTarget),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          if (savings.error != null) ...[
            _ErrorBanner(message: savings.error!),
            const SizedBox(height: AppSpacing.md),
          ],
          BalanceCard(balance: savings.balance),
          const SizedBox(height: AppSpacing.base),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  title: 'Nabung',
                  icon: CupertinoIcons.plus_circle,
                  expand: true,
                  onPressed: () =>
                      _openTransactionSheet(TransactionType.income),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  title: 'Pakai',
                  icon: CupertinoIcons.minus_circle,
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () =>
                      _openTransactionSheet(TransactionType.expense),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transaksi Terbaru',
                  style: AppTypography.title3.copyWith(
                    color: colors.textPrimary,
                    fontSize: 18,
                  ),
                ),
              ),
              if (savings.transactions.isNotEmpty)
                GestureDetector(
                  onTap: () => context.push(AppRoutes.savingsHistory),
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    'Lihat semua',
                    style: AppTypography.label.copyWith(color: colors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (savings.isLoading && savings.transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CupertinoActivityIndicator()),
            )
          else if (savings.transactions.isEmpty)
            const AppEmptyState(
              icon: CupertinoIcons.doc_text,
              title: 'Belum ada transaksi',
              message: 'Mulai nabung atau catat pengeluaran pertama kamu',
            )
          else
            AppGroupedSurface(
              radius: AppRadius.large,
              glass: false,
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.base),
                      child: Container(height: 0.5, color: colors.separator),
                    ),
                  TransactionRow(transaction: recent[i]),
                ],
              ],
            ),
          const SliverGap(AppSpacing.sm),
          _UserHint(user: settings.currentUser),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.mediumAll,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: colors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.label.copyWith(
                color: colors.textPrimary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: colors.errorLight,
        borderRadius: AppRadius.mediumAll,
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 17,
            color: colors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.footnote.copyWith(color: colors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserHint extends StatelessWidget {
  const _UserHint({required this.user});

  final UserName user;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final accent = userColor(user);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(userIcon(user), size: 12, color: accent),
          const SizedBox(width: 4),
          Text(
            'Transaksi atas nama ${user.label}',
            style: AppTypography.caption.copyWith(
              color: theme.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Add-income / add-expense sheet. Validates locally (same rules),
/// then writes through [SavingsController].
class TransactionSheet extends ConsumerStatefulWidget {
  const TransactionSheet({
    super.key,
    required this.type,
    required this.currentBalance,
    required this.initialUser,
  });

  final TransactionType type;
  final int currentBalance;
  final UserName initialUser;

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late UserName _user = widget.initialUser;
  bool _saving = false;
  String? _error;

  bool get _isIncome => widget.type.isIncome;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _preview => parseFormattedNumber(_amount.text);

  Future<void> _submit() async {
    final amount = _preview;
    if (amount <= 0) {
      setState(() => _error = 'Masukkan jumlah yang valid');
      return;
    }
    if (!_isIncome && _note.text.trim().isEmpty) {
      setState(() => _error = 'Catatan pemakaian wajib diisi');
      return;
    }
    if (!_isIncome && amount > widget.currentBalance) {
      setState(
        () => _error =
            'Saldo saat ini ${formatCurrency(widget.currentBalance)}, '
            'tidak cukup untuk pengeluaran ${formatCurrency(amount)}',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final failure = await ref
        .read(savingsProvider.notifier)
        .addTransaction(
          type: widget.type,
          amount: amount,
          note: _note.text.trim(),
          user: _user,
        );
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = failure;
      });
      return;
    }
    await ref.read(appSettingsProvider.notifier).setCurrentUser(_user);
    if (mounted) Navigator.of(context).pop('saved');
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = _isIncome ? colors.success : colors.error;
    final remaining = widget.currentBalance - _preview;

    return AppSheetBody(
      icon: _isIncome
          ? CupertinoIcons.arrow_down_circle
          : CupertinoIcons.arrow_up_circle,
      iconColor: accent,
      title: _isIncome ? 'Tambah Tabungan' : 'Catat Pemakaian',
      subtitle: 'Atas nama ${_user.label}',
      children: [
        if (_error != null) ...[
          _InlineError(message: _error!),
          const SizedBox(height: AppSpacing.md),
        ],
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.mediumAll,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Rp',
                style: AppTypography.title2.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _preview > 0 ? formatNumber(_preview) : '0',
                style: AppTypography.title1.copyWith(
                  color: _preview > 0
                      ? colors.textPrimary
                      : colors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        AppTextField(
          label: 'Jumlah',
          placeholder: '0',
          controller: _amount,
          prefixIcon: CupertinoIcons.money_dollar,
          keyboardType: TextInputType.number,
          formatThousands: true,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: _isIncome ? 'Catatan (opsional)' : 'Catatan',
          placeholder: _isIncome ? 'Gaji bulanan' : 'Belanja',
          controller: _note,
          prefixIcon: CupertinoIcons.pencil,
          onChanged: (_) => setState(() => _error = null),
        ),
        if (!_isIncome && _preview > 0) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text('Sisa saldo', style: theme.footnote)),
              Text(
                formatCurrency(remaining),
                style: AppTypography.callout.copyWith(
                  color: remaining >= 0 ? colors.textPrimary : colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.base),
        Row(
          children: [
            Text('Atas nama', style: theme.label),
            const Spacer(),
            for (final user in UserName.values) ...[
              _UserChip(
                user: user,
                selected: _user == user,
                onTap: () => setState(() => _user = user),
              ),
              if (user != UserName.values.last)
                const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                title: 'Batal',
                variant: AppButtonVariant.ghost,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                title: 'Simpan',
                variant: _isIncome
                    ? AppButtonVariant.primary
                    : AppButtonVariant.danger,
                expand: true,
                loading: _saving,
                onPressed: _saving ? null : _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.errorLight,
        borderRadius: AppRadius.mediumAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 16,
            color: colors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.footnote.copyWith(color: colors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserChip extends StatelessWidget {
  const _UserChip({
    required this.user,
    required this.selected,
    required this.onTap,
  });

  final UserName user;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = userColor(user);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.13) : null,
          borderRadius: AppRadius.pillAll,
          border: Border.all(color: selected ? accent : context.colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              userIcon(user),
              size: 12,
              color: selected ? accent : context.colors.textTertiary,
            ),
            const SizedBox(width: 4),
            Text(
              user.label,
              style: AppTypography.caption.copyWith(
                color: selected ? accent : context.colors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header sync button with a spinning indicator while loading.
class SyncButton extends StatefulWidget {
  const SyncButton({
    super.key,
    required this.isSyncing,
    required this.onPressed,
  });

  final bool isSyncing;
  final VoidCallback onPressed;

  @override
  State<SyncButton> createState() => _SyncButtonState();
}

class _SyncButtonState extends State<SyncButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isSyncing) _controller.repeat();
  }

  @override
  void didUpdateWidget(SyncButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSyncing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isSyncing && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Sinkronkan data',
      button: true,
      child: GestureDetector(
        onTap: widget.isSyncing ? null : widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: widget.isSyncing ? colors.primaryLight : colors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.isSyncing ? colors.primary : colors.border,
            ),
          ),
          child: RotationTransition(
            turns: reduceMotion ? const AlwaysStoppedAnimation(0) : _controller,
            child: Icon(
              widget.isSyncing
                  ? CupertinoIcons.refresh
                  : CupertinoIcons.arrow_2_circlepath,
              size: 21,
              color: widget.isSyncing ? colors.primary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
