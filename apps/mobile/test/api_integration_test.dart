@Tags(['integration'])
library;

import 'dart:io';

import 'package:enznrinn/core/data/api_repositories.dart';
import 'package:enznrinn/core/errors/api_exception.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/network/api_client.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs against a live Go backend.
///
///   DATABASE_URL=... go -C backend run ./cmd/server
///   flutter test --dart-define=API_URL=http://127.0.0.1:18080 \
///     --tags integration test/api_integration_test.dart
const _baseUrl = String.fromEnvironment('API_URL', defaultValue: '');

void main() {
  if (_baseUrl.isEmpty) {
    test('api integration skipped (no API_URL)', () {}, skip: true);
    return;
  }

  late ApiClient client;
  late TransactionsApi transactions;
  late BalanceApi balance;
  late TargetsApi targets;
  late WishlistApi wishlist;
  late DiaryApi diary;
  late CycleApi cycle;

  setUpAll(() {
    client = ApiClient(baseUrl: _baseUrl);
    transactions = TransactionsApi(client);
    balance = BalanceApi(client);
    targets = TargetsApi(client);
    wishlist = WishlistApi(client);
    diary = DiaryApi(client);
    cycle = CycleApi(client);
  });

  test('health endpoint is reachable', () async {
    final res = await client.raw.get<dynamic>(
      '$_baseUrl/healthz',
      options: null,
    );
    expect(res.statusCode, 200);
  });

  test('transaction CRUD updates the derived balance', () async {
    final before = await balance.get();
    final created = await transactions.create(
      user: UserName.noval,
      type: TransactionType.income,
      amount: 250000,
      note: 'integration income',
      date: DateTime.now(),
    );
    expect(created.amount, 250000);
    expect(created.type, TransactionType.income);
    expect(created.user, UserName.noval);

    final afterIncome = await balance.get();
    expect(afterIncome.current, before.current + 250000);
    expect(afterIncome.totalIncome, before.totalIncome + 250000);

    final expense = await transactions.create(
      user: UserName.kharin,
      type: TransactionType.expense,
      amount: 50000,
      note: 'integration expense',
      date: DateTime.now(),
    );
    final afterExpense = await balance.get();
    expect(afterExpense.current, before.current + 200000);
    expect(afterExpense.totalExpense, before.totalExpense + 50000);

    final list = await transactions.list();
    expect(list.any((t) => t.id == created.id), isTrue);
    // Newest first, and the running balance is server-derived.
    expect(list.first.id, expense.id);
    expect(list.first.balance, afterExpense.current);

    await transactions.remove(expense.id);
    await transactions.remove(created.id);
    final restored = await balance.get();
    expect(restored.current, before.current);
  });

  test('expense beyond the balance is rejected with INSUFFICIENT_BALANCE',
      () async {
    final current = await balance.get();
    try {
      await transactions.create(
        user: UserName.noval,
        type: TransactionType.expense,
        amount: current.current + 1000000,
        note: 'should fail',
      );
      fail('expected an ApiException');
    } on ApiException catch (e) {
      expect(e.code, 'INSUFFICIENT_BALANCE');
      expect(e.status, 400);
    }
  });

  test('target create/update/delete round-trips', () async {
    final created = await targets.create(
      targetAmount: 1000000,
      deadline: DateTime.now().add(const Duration(days: 30)),
    );
    expect(created.targetAmount, 1000000);

    final list = await targets.list();
    expect(list.any((t) => t.id == created.id), isTrue);

    final updated = await targets.update(
      created.id,
      targetAmount: 2000000,
    );
    expect(updated.targetAmount, 2000000);

    await targets.remove(created.id);
    final after = await targets.list();
    expect(after.any((t) => t.id == created.id), isFalse);
  });

  test('wishlist create/toggle/delete', () async {
    final created = await wishlist.create(
      id: 'it-wish-${DateTime.now().microsecondsSinceEpoch}',
      name: 'integration wishlist',
      priority: Priority.high,
      user: UserName.kharin,
      price: 150000,
      notes: 'notes',
    );
    expect(created.priority, Priority.high);
    expect(created.price, 150000);

    await wishlist.update(created.id, isAchieved: true);
    final list = await wishlist.list();
    expect(list.firstWhere((w) => w.id == created.id).isAchieved, isTrue);

    await wishlist.remove(created.id);
  });

  test('diary enforces one entry per day', () async {
    final date = DateTime.now();
    final first = await diary.save(
      date: date,
      content: 'integration first',
      user: UserName.noval,
      mood: MoodType.happy,
    );
    final second = await diary.save(
      date: date,
      content: 'integration second',
      user: UserName.noval,
      mood: MoodType.love,
    );
    expect(second.id, first.id);
    expect(second.content, 'integration second');
    expect(second.mood, MoodType.love);

    await diary.remove(first.id);
    final list = await diary.list();
    expect(list.any((d) => d.id == first.id), isFalse);
  });

  test('history returns server-filtered items and totals', () async {
    final created = await transactions.create(
      user: UserName.noval,
      type: TransactionType.income,
      amount: 75000,
      note: 'history filter',
    );
    final page = await transactions.history(type: 'income', user: 'Noval');
    expect(page.items.any((t) => t.id == created.id), isTrue);
    expect(page.items.every((t) => t.type == TransactionType.income), isTrue);
    expect(page.items.every((t) => t.user == UserName.noval), isTrue);
    expect(page.summary.income, greaterThanOrEqualTo(75000));
    expect(page.total, page.items.length);

    final expenses = await transactions.history(type: 'expense');
    expect(expenses.items.every((t) => !t.type.isIncome), isTrue);

    await transactions.remove(created.id);
  });

  test('targets expose server-derived progress detail', () async {
    // Balance is shared, so aim above it to guarantee an incomplete target.
    final current = (await balance.get()).current;
    const goal = 1000000;
    final targetAmount = current + goal;

    final created = await targets.create(
      targetAmount: targetAmount,
      deadline: DateTime.now().add(const Duration(days: 10)),
    );
    final progress = created.progress;
    expect(progress.isCompleted, isFalse);
    expect(progress.daysLeft, inInclusiveRange(9, 10));
    expect(
      progress.fraction,
      closeTo(created.currentAmount / targetAmount, 1e-9),
    );
    expect(
      progress.dailyNeeded,
      (goal / progress.daysLeft).ceil(),
    );

    await targets.remove(created.id);
  });

  test('cycle overview derives status, grid and phase copy', () async {
    await cycle.save(
      CycleData(
        lastPeriodStart: dayOnly(DateTime.now()),
        cycleLength: 28,
        periodDuration: 5,
      ),
    );

    final overview = await cycle.overview();
    expect(overview, isNotNull);
    expect(overview!.cycleLength, 28);
    expect(overview.status.hasStarted, isTrue);
    expect(overview.status.dayInCycle, 1);
    expect(overview.status.isPeriodDay, isTrue);
    expect(overview.status.phase, CyclePhase.menstruation);
    expect(overview.weeks, isNotEmpty);
    expect(overview.weeks.every((w) => w.length == 7), isTrue);
    expect(
      overview.weeks.expand((w) => w).whereType<CycleDay>(),
      isNotEmpty,
    );
    expect(overview.phases[CyclePhase.luteal]!.label, contains('Luteal'));
    expect(overview.phases[CyclePhase.luteal]!.tips, isNotEmpty);

    await cycle.reset();
    expect(await cycle.overview(), isNull);
  });

  test('cycle saves and reloads the singleton', () async {
    final saved = await cycle.save(
      CycleData(
        lastPeriodStart: DateTime.now(),
        cycleLength: 28,
        periodDuration: 5,
      ),
    );
    expect(saved.cycleLength, 28);

    final reloaded = await cycle.get();
    expect(reloaded?.cycleLength, 28);
    expect(reloaded?.periodDuration, 5);
    expect(
      dayOnly(reloaded!.lastPeriodStart),
      dayOnly(saved.lastPeriodStart),
    );
  });

  test('validation errors surface with the backend message', () async {
    try {
      await transactions.create(
        user: UserName.noval,
        type: TransactionType.income,
        amount: 0,
        note: 'invalid',
      );
      fail('expected an ApiException');
    } on ApiException catch (e) {
      expect(e.code, 'VALIDATION_ERROR');
      expect(e.message, isNotEmpty);
    }
  });

  tearDownAll(() {
    client.raw.close();
    // Keep the analyzer honest about dart:io usage in this suite.
    if (Platform.isWindows) {
      expect(Platform.pathSeparator, anyOf('/', r'\'));
    }
  });
}
