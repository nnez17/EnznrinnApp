import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/savings/presentation/widgets/target_progress.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The client renders server-derived progress verbatim: no local date math,
/// no re-aggregation. These tests fail if the widgets start recomputing.
void main() {
  setUpAll(() => initializeFormatters());

  Widget host(Widget child) => CupertinoApp(
        home: AppThemeScope(
          theme: AppTheme.resolve(AppThemeMode.light, AppAppearance.modernIOS),
          child: child,
        ),
      );

  SavingsTarget targetWith(TargetProgress progress) => SavingsTarget(
        id: 't1',
        targetAmount: 1000000,
        currentAmount: 250000,
        progress: progress,
        deadline: DateTime(2027, 1, 31),
        createdAt: DateTime(2026, 12, 1),
      );

  group('target progress comes from the server', () {
    testWidgets('deadline strip shows server daysLeft and dailyNeeded',
        (tester) async {
      // Deliberately inconsistent with the deadline date: the widget must
      // trust the payload, proving there is no client-side recomputation.
      final target = targetWith(const TargetProgress(
        fraction: 0.25,
        daysLeft: 7,
        dailyNeeded: 107143,
        isCompleted: false,
        isOverdue: false,
      ));

      await tester.pumpWidget(host(
        TargetDeadlineRow(target: target, currentBalance: 250000),
      ));

      expect(find.text('7 hari'), findsOneWidget);
      expect(find.text('Hari Tersisa'), findsOneWidget);
      expect(find.textContaining('107.143'), findsOneWidget);
    });

    testWidgets('overdue state and completed state follow the payload',
        (tester) async {
      final overdue = targetWith(const TargetProgress(
        fraction: 0.25,
        daysLeft: -3,
        dailyNeeded: 0,
        isCompleted: false,
        isOverdue: true,
      ));
      await tester.pumpWidget(host(
        TargetDeadlineRow(target: overdue, currentBalance: 250000),
      ));
      expect(find.text('Terlambat'), findsOneWidget);
      expect(find.text('3 hari'), findsOneWidget);
      expect(find.text('Per Hari'), findsNothing);

      final done = targetWith(const TargetProgress(
        fraction: 1,
        daysLeft: 30,
        dailyNeeded: 0,
        isCompleted: true,
        isOverdue: false,
      ));
      await tester.pumpWidget(host(
        TargetDeadlineRow(target: done, currentBalance: 1000000),
      ));
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Per Hari'), findsNothing);
    });

    testWidgets('metric row uses target amounts from the payload',
        (tester) async {
      await tester.pumpWidget(host(
        TargetMetricRow(target: targetWith(TargetProgress.zero), currentBalance: 250000),
      ));
      expect(find.text('Rp 1.000.000'), findsOneWidget);
      expect(find.text('Rp 250.000'), findsOneWidget);
      expect(find.text('Rp 750.000'), findsOneWidget);
    });
  });

  group('cycle overview parses server payload', () {
    test('reads status, grid, palette and copy', () {
      final overview = CycleOverview.fromJson({
        'year': 2026,
        'month': 12,
        'cycleLength': 28,
        'periodDuration': 5,
        'status': {
          'daysUntil': 13,
          'nextPeriodDate': '2026-12-18',
          'isPeriodDay': false,
          'phase': 'luteal',
          'dayInCycle': 16,
          'hasStarted': true,
        },
        'weeks': [
          [
            null,
            null,
            {
              'date': '2026-12-01',
              'phase': 'follicular',
              'dayInCycle': 12,
              'isFuture': false,
              'isToday': false,
            },
            {
              'date': '2026-12-05',
              'phase': 'luteal',
              'dayInCycle': 16,
              'isFuture': false,
              'isToday': true,
            },
          ],
        ],
        'phases': {
          'luteal': {
            'label': 'Luteal (PMS)',
            'description': 'desc',
            'tips': 'tips',
            'color': '#8A63B8',
            'bgColor': '#F1EBF9',
            'icon': 'moon',
          },
        },
      });

      expect(overview.cycleLength, 28);
      expect(overview.status.dayInCycle, 16);
      expect(overview.status.phase, CyclePhase.luteal);
      expect(overview.status.nextPeriodDate, DateTime(2026, 12, 18));
      expect(overview.weeks.single.length, 4);
      expect(overview.weeks.single[0], isNull);
      expect(overview.weeks.single[3]!.isToday, isTrue);
      expect(overview.phases[CyclePhase.luteal]!.color, 0xFF8A63B8);
      expect(overview.phases[CyclePhase.luteal]!.bgColor, 0xFFF1EBF9);
      // Phases missing from the payload still resolve to a usable entry.
      expect(overview.phases[CyclePhase.ovulation]!.label, '');
    });

    test('null payload means the cycle is not configured', () {
      expect(CycleOverview.fromJson({
        'year': 2026,
        'month': 12,
        'status': {'hasStarted': false},
        'weeks': <dynamic>[],
        'phases': <String, dynamic>{},
      }).status.hasStarted, isFalse);
    });
  });

  group('history page parses server aggregates', () {
    test('keeps items, totals and order', () {
      final page = HistoryPage.fromJson({
        'items': [
          {
            'id': 'a',
            'user': 'Noval',
            'type': 'income',
            'amount': 1500000,
            'note': 'gaji',
            'date': '2026-12-05T15:02:15.905049+07:00',
            'balance': 1250000,
          },
          {
            'id': 'b',
            'user': 'Kharin',
            'type': 'expense',
            'amount': 250000,
            'note': 'belanja',
            'date': '2026-12-05T15:02:16.000000+07:00',
            'balance': 1250000,
          },
        ],
        'summary': {'income': 1500000, 'expense': 250000, 'balance': 1250000},
        'total': 2,
      });

      expect(page.total, 2);
      expect(page.items.first.id, 'a');
      expect(page.items.first.user, UserName.noval);
      expect(page.items.last.type, TransactionType.expense);
      expect(page.summary.income, 1500000);
      expect(page.summary.expense, 250000);
      expect(page.summary.balance, 1250000);
    });
  });
}
