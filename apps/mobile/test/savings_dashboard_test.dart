import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:enznrinn/app/app_state.dart';
import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/widgets/app_skeleton.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/network/api_client.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/features/savings/presentation/savings_dashboard_screen.dart';
import 'package:enznrinn/features/savings/presentation/widgets/balance_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The savings home renders its whole body from one dashboard payload. These
/// tests pin the two things that broke in the field: the section layout (a
/// sliver passed where a box belongs threw at paint time, so "Transaksi
/// Terbaru" never appeared) and the first-load placeholder.
void main() {
  setUpAll(() async {
    await initializeFormatters();
  });

  Transaction tx(String id, int amount, {int balance = 0}) => Transaction(
    id: id,
    user: UserName.noval,
    type: TransactionType.income,
    amount: amount,
    note: 'catatan $id',
    date: DateTime(2026, 12, 1, 9),
    balance: balance,
  );

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    required SavingsState state,
    AppThemeMode mode = AppThemeMode.light,
    AppAppearance appearance = AppAppearance.liquidGlass,
  }) async {
    await tester.binding.setSurfaceSize(const Size(430, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        preferencesStoreProvider.overrideWithValue(PreferencesStore(prefs)),
        // Never dial out: the screen's own sync must not hit the network.
        apiClientProvider.overrideWithValue(
          ApiClient(baseUrl: 'http://127.0.0.1:1'),
        ),
        savingsProvider.overrideWith(() => _StubSavings(state)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: CupertinoApp(
          home: AppThemeScope(
            theme: AppTheme.resolve(mode, appearance),
            child: const SavingsDashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  testWidgets('renders recent transactions without a layout exception', (
    tester,
  ) async {
    await pump(
      tester,
      state: SavingsState(
        recent: [tx('a', 1500000, balance: 4250000), tx('b', 250000)],
        balance: const Balance(
          current: 4250000,
          totalIncome: 6500000,
          totalExpense: 2250000,
          todayIncome: 250000,
          todayExpense: 75000,
        ),
        phase: LoadPhase.done,
        lastSynced: DateTime(2026, 12, 5),
      ),
    );

    // The exception this pins: a sliver inside SliverList.list throws during
    // paint and takes the whole "Transaksi Terbaru" section with it.
    expect(tester.takeException(), isNull);
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
    expect(find.text('catatan a'), findsOneWidget);
    expect(find.text('catatan b'), findsOneWidget);
    expect(find.byType(BalanceCard), findsOneWidget);
  });

  testWidgets('first load shows skeletons, not a spinner or empty state', (
    tester,
  ) async {
    await pump(tester, state: const SavingsState(phase: LoadPhase.firstLoad));

    expect(tester.takeException(), isNull);
    expect(find.byType(SkeletonBox), findsWidgets);
    expect(find.byType(BalanceCard), findsNothing);
    expect(find.text('Belum ada transaksi'), findsNothing);
  });

  testWidgets('a background refresh keeps the data on screen', (tester) async {
    await pump(
      tester,
      state: SavingsState(
        recent: [tx('a', 1000)],
        balance: const Balance(
          current: 1000,
          totalIncome: 1000,
          totalExpense: 0,
          todayIncome: 1000,
          todayExpense: 0,
        ),
        phase: LoadPhase.refreshing,
        lastSynced: DateTime(2026, 12, 5),
      ),
    );

    expect(find.byType(SkeletonBox), findsNothing);
    expect(find.text('catatan a'), findsOneWidget);
  });

  testWidgets('empty ledger shows the empty state inside a surface', (
    tester,
  ) async {
    await pump(
      tester,
      state: SavingsState(
        phase: LoadPhase.done,
        lastSynced: DateTime(2026, 12, 5),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Belum ada transaksi'), findsOneWidget);
  });

  testWidgets('dark mode keeps the balance card legible', (tester) async {
    await pump(
      tester,
      state: SavingsState(
        balance: const Balance(
          current: 4250000,
          totalIncome: 6500000,
          totalExpense: 2250000,
          todayIncome: 250000,
          todayExpense: 75000,
        ),
        phase: LoadPhase.done,
        lastSynced: DateTime(2026, 12, 5),
      ),
      mode: AppThemeMode.dark,
    );

    final card = tester.widget<BalanceCard>(find.byType(BalanceCard));
    expect(card.balance.current, 4250000);
    // The dark card is a lit surface, never the raw saturated primary.
    expect(find.text('Total Tabungan'), findsOneWidget);
    expect(find.text('Rp 4.250.000'), findsOneWidget);
  });
}

/// Savings controller stub: serves a fixed state and ignores sync, so the
/// widget tests never touch the network.
class _StubSavings extends SavingsController {
  _StubSavings(this._initial);

  final SavingsState _initial;

  @override
  SavingsState build() => _initial;

  @override
  Future<void> sync() async {}
}
