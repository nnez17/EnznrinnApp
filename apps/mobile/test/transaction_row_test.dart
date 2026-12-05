import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/savings/presentation/widgets/transaction_row.dart';

/// The row has three competing columns (note/date, amount, running balance).
/// They previously overlapped on narrow screens because the amount block was
/// capped against the screen width instead of the row's own space.
void main() {
  setUpAll(() async => initializeFormatters());

  Future<void> pumpRow(WidgetTester tester, double width) async {
    await tester.binding.setSurfaceSize(Size(width, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      CupertinoApp(
        home: AppThemeScope(
          theme: AppTheme.resolve(
            AppThemeMode.light,
            AppAppearance.liquidGlass,
          ),
          child: ListView(
            children: [
              TransactionRow(
                transaction: Transaction(
                  id: 'x',
                  user: UserName.noval,
                  type: TransactionType.expense,
                  amount: 90000,
                  note: 'Bensin',
                  date: DateTime(2026, 12, 3),
                  balance: 3000000,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('amount and running balance stay clear of the date at $width', (
      tester,
    ) async {
      await pumpRow(tester, width);

      expect(tester.takeException(), isNull);
      final saldo = tester.getRect(find.textContaining('Saldo'));
      final date = tester.getRect(find.textContaining('03 Des'));
      expect(
        saldo.left - date.right,
        greaterThan(0),
        reason: 'the running balance overlaps the date column',
      );
    });
  }

  testWidgets('a long note ellipsizes instead of pushing the amount out', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      CupertinoApp(
        home: AppThemeScope(
          theme: AppTheme.resolve(
            AppThemeMode.light,
            AppAppearance.liquidGlass,
          ),
          child: ListView(
            children: [
              TransactionRow(
                transaction: Transaction(
                  id: 'y',
                  user: UserName.kharin,
                  type: TransactionType.expense,
                  amount: 12500000,
                  note: 'Belanja bulanan di supermarket dekat rumah',
                  date: DateTime(2026, 12, 3),
                  balance: 3000000,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rp 12.500.000'), findsOneWidget);
  });
}
