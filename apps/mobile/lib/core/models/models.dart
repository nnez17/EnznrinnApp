import 'package:flutter/foundation.dart';

enum UserName {
  noval('Noval'),
  kharin('Kharin');

  const UserName(this.label);
  final String label;

  static UserName fromServer(String? raw) =>
      raw == 'Kharin' ? UserName.kharin : UserName.noval;
}

enum TransactionType {
  income('income'),
  expense('expense');

  const TransactionType(this.wire);
  final String wire;

  bool get isIncome => this == TransactionType.income;

  static TransactionType fromServer(String raw) =>
      raw == 'income' ? TransactionType.income : TransactionType.expense;
}

enum Priority {
  low('low', 'Rendah'),
  medium('medium', 'Sedang'),
  high('high', 'Tinggi');

  const Priority(this.wire, this.label);
  final String wire;
  final String label;

  static Priority fromServer(String raw) => switch (raw) {
        'low' => Priority.low,
        'high' => Priority.high,
        _ => Priority.medium,
      };
}

enum MoodType {
  happy('happy', '😊', 'Senang'),
  love('love', '🥰', 'Sayang'),
  excited('excited', '😆', 'Semangat'),
  neutral('neutral', '😐', 'Biasa'),
  sad('sad', '😢', 'Sedih'),
  stressed('stressed', '😰', 'Stres');

  const MoodType(this.wire, this.emoji, this.label);
  final String wire;
  final String emoji;
  final String label;

  static MoodType? fromServer(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final m in MoodType.values) {
      if (m.wire == raw) return m;
    }
    return null;
  }
}

enum CyclePhase {
  menstruation('menstruation'),
  follicular('follicular'),
  ovulation('ovulation'),
  luteal('luteal');

  const CyclePhase(this.wire);
  final String wire;

  static CyclePhase fromServer(String raw) => switch (raw) {
        'menstruation' => CyclePhase.menstruation,
        'follicular' => CyclePhase.follicular,
        'ovulation' => CyclePhase.ovulation,
        _ => CyclePhase.luteal,
      };
}

/// Everything the savings home renders, in one server response
/// (`GET /dashboard`). One round trip replaces five.
@immutable
class Dashboard {
  const Dashboard({
    required this.balance,
    required this.recent,
    required this.target,
    required this.wishlist,
    required this.diary,
  });

  final Balance balance;
  final List<Transaction> recent;
  final SavingsTarget? target;
  final List<WishlistItem> wishlist;
  final List<DiaryEntry> diary;

  factory Dashboard.fromJson(Map<String, dynamic> json) => Dashboard(
    balance: Balance.fromJson(
      json['balance'] as Map<String, dynamic>? ?? const {},
    ),
    recent: [
      for (final item in json['recent'] as List<dynamic>? ?? const [])
        Transaction.fromJson(item as Map<String, dynamic>),
    ],
    target: json['target'] == null
        ? null
        : SavingsTarget.fromJson(json['target'] as Map<String, dynamic>),
    wishlist: [
      for (final item in json['wishlist'] as List<dynamic>? ?? const [])
        WishlistItem.fromJson(item as Map<String, dynamic>),
    ],
    diary: [
      for (final item in json['diary'] as List<dynamic>? ?? const [])
        DiaryEntry.fromJson(item as Map<String, dynamic>),
    ],
  );
}

/// Filtered history page + totals, both computed by the server.
@immutable
class HistoryPage {
  const HistoryPage({
    required this.items,
    required this.summary,
    required this.total,
  });

  final List<Transaction> items;
  final HistorySummary summary;
  final int total;

  factory HistoryPage.fromJson(Map<String, dynamic> json) => HistoryPage(
        items: [
          for (final item in json['items'] as List<dynamic>? ?? const [])
            Transaction.fromJson(item as Map<String, dynamic>),
        ],
        summary: HistorySummary.fromJson(
          json['summary'] as Map<String, dynamic>? ?? const {},
        ),
        total: (json['total'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class HistorySummary {
  const HistorySummary({
    required this.income,
    required this.expense,
    required this.balance,
  });

  static const zero = HistorySummary(income: 0, expense: 0, balance: 0);

  final int income;
  final int expense;
  final int balance;

  factory HistorySummary.fromJson(Map<String, dynamic> json) => HistorySummary(
        income: (json['income'] as num?)?.toInt() ?? 0,
        expense: (json['expense'] as num?)?.toInt() ?? 0,
        balance: (json['balance'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class Transaction {
  const Transaction({
    required this.id,
    required this.user,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    required this.balance,
  });

  final String id;
  final UserName? user;
  final TransactionType type;
  final int amount;
  final String note;
  final DateTime date;
  final int balance;

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        user: json['user'] == null ? null : UserName.fromServer(json['user'] as String),
        type: TransactionType.fromServer(json['type'] as String),
        amount: (json['amount'] as num).toInt(),
        note: (json['note'] as String?) ?? '',
        date: DateTime.parse(json['date'] as String).toLocal(),
        balance: (json['balance'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class Balance {
  const Balance({
    required this.current,
    required this.totalIncome,
    required this.totalExpense,
    required this.todayIncome,
    required this.todayExpense,
  });

  final int current;
  final int totalIncome;
  final int totalExpense;
  final int todayIncome;
  final int todayExpense;

  static const Balance zero = Balance(
    current: 0,
    totalIncome: 0,
    totalExpense: 0,
    todayIncome: 0,
    todayExpense: 0,
  );

  factory Balance.fromJson(Map<String, dynamic> json) => Balance(
        current: (json['balance'] as num).toInt(),
        totalIncome: (json['totalIncome'] as num).toInt(),
        totalExpense: (json['totalExpense'] as num).toInt(),
        todayIncome: (json['todayIncome'] as num?)?.toInt() ?? 0,
        todayExpense: (json['todayExpense'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class SavingsTarget {
  const SavingsTarget({
    required this.id,
    required this.targetAmount,
    required this.currentAmount,
    required this.progress,
    required this.deadline,
    required this.createdAt,
  });

  final String id;
  final int targetAmount;
  final int currentAmount;

  /// Server-derived (fraction, daysLeft, dailyNeeded, …).
  final TargetProgress progress;
  final DateTime deadline;
  final DateTime createdAt;

  factory SavingsTarget.fromJson(Map<String, dynamic> json) => SavingsTarget(
        id: json['id'] as String,
        targetAmount: (json['targetAmount'] as num).toInt(),
        currentAmount: (json['currentAmount'] as num?)?.toInt() ?? 0,
        progress: TargetProgress.fromJson(
          json['detail'] as Map<String, dynamic>? ?? const {},
        ),
        deadline: DateTime.parse(json['deadline'] as String).toLocal(),
        createdAt: json['createdAt'] == null
            ? DateTime.now()
            : DateTime.parse(json['createdAt'] as String).toLocal(),
      );
}

@immutable
class TargetProgress {
  const TargetProgress({
    required this.fraction,
    required this.daysLeft,
    required this.dailyNeeded,
    required this.isCompleted,
    required this.isOverdue,
  });

  static const zero = TargetProgress(
    fraction: 0,
    daysLeft: 0,
    dailyNeeded: 0,
    isCompleted: false,
    isOverdue: false,
  );

  final double fraction;
  final int daysLeft;
  final int dailyNeeded;
  final bool isCompleted;
  final bool isOverdue;

  factory TargetProgress.fromJson(Map<String, dynamic> json) => TargetProgress(
        fraction: (json['fraction'] as num?)?.toDouble() ?? 0,
        daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
        dailyNeeded: (json['dailyNeeded'] as num?)?.toInt() ?? 0,
        isCompleted: json['isCompleted'] as bool? ?? false,
        isOverdue: json['isOverdue'] as bool? ?? false,
      );
}

@immutable
class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.name,
    required this.price,
    required this.priority,
    required this.notes,
    required this.isAchieved,
    required this.createdAt,
    required this.user,
  });

  final String id;
  final String name;
  final int? price;
  final Priority priority;
  final String? notes;
  final bool isAchieved;
  final DateTime createdAt;
  final UserName user;

  factory WishlistItem.fromJson(Map<String, dynamic> json) => WishlistItem(
        id: json['id'] as String,
        name: json['name'] as String,
        price: (json['price'] as num?)?.toInt(),
        priority: Priority.fromServer(json['priority'] as String? ?? 'medium'),
        notes: (json['notes'] as String?)?.isEmpty ?? true
            ? null
            : json['notes'] as String,
        isAchieved: json['isAchieved'] as bool? ?? false,
        createdAt: json['createdAt'] == null
            ? DateTime.now()
            : DateTime.parse(json['createdAt'] as String).toLocal(),
        user: UserName.fromServer(json['user'] as String?),
      );

  WishlistItem copyWith({bool? isAchieved}) => WishlistItem(
        id: id,
        name: name,
        price: price,
        priority: priority,
        notes: notes,
        isAchieved: isAchieved ?? this.isAchieved,
        createdAt: createdAt,
        user: user,
      );
}

@immutable
class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.date,
    required this.content,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  final String id;
  final DateTime date;
  final String content;
  final MoodType? mood;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserName user;

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String).toLocal(),
        content: json['content'] as String,
        mood: MoodType.fromServer(json['mood'] as String?),
        createdAt: json['createdAt'] == null
            ? DateTime.now()
            : DateTime.parse(json['createdAt'] as String).toLocal(),
        updatedAt: json['updatedAt'] == null
            ? DateTime.now()
            : DateTime.parse(json['updatedAt'] as String).toLocal(),
        user: UserName.fromServer(json['user'] as String?),
      );
}

@immutable
class CycleData {
  const CycleData({
    required this.lastPeriodStart,
    required this.cycleLength,
    required this.periodDuration,
  });

  final DateTime lastPeriodStart;
  final int cycleLength;
  final int periodDuration;

  factory CycleData.fromJson(Map<String, dynamic> json) => CycleData(
        lastPeriodStart: DateTime.parse(json['lastPeriodStart'] as String).toLocal(),
        cycleLength: (json['cycleLength'] as num).toInt(),
        periodDuration: (json['periodDuration'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'lastPeriodStart': lastPeriodStart.toUtc().toIso8601String(),
        'cycleLength': cycleLength,
        'periodDuration': periodDuration,
      };
}

/// One month of derived cycle data (server computes status + grid + copy).
@immutable
class CycleOverview {
  const CycleOverview({
    required this.year,
    required this.month,
    required this.cycleLength,
    required this.periodDuration,
    required this.status,
    required this.weeks,
    required this.phases,
  });

  final int year;
  final int month;
  final int cycleLength;
  final int periodDuration;
  final CycleStatus status;
  final List<List<CycleDay?>> weeks;
  final Map<CyclePhase, PhaseInfo> phases;

  factory CycleOverview.fromJson(Map<String, dynamic> json) => CycleOverview(
        year: (json['year'] as num).toInt(),
        month: (json['month'] as num).toInt(),
        cycleLength: (json['cycleLength'] as num?)?.toInt() ?? 28,
        periodDuration: (json['periodDuration'] as num?)?.toInt() ?? 5,
        status: CycleStatus.fromJson(json['status'] as Map<String, dynamic>),
        weeks: [
          for (final week in json['weeks'] as List<dynamic>)
            [
              for (final day in week as List<dynamic>)
                day == null
                    ? null
                    : CycleDay.fromJson(day as Map<String, dynamic>),
            ],
        ],
        phases: {
          for (final phase in CyclePhase.values)
            phase: PhaseInfo.fromJson(
              (json['phases'] as Map<String, dynamic>?)?[phase.wire]
                      as Map<String, dynamic>? ??
                  const {},
            ),
        },
      );
}

@immutable
class CycleStatus {
  const CycleStatus({
    required this.daysUntil,
    required this.nextPeriodDate,
    required this.isPeriodDay,
    required this.phase,
    required this.dayInCycle,
    required this.hasStarted,
  });

  final int daysUntil;
  final DateTime? nextPeriodDate;
  final bool isPeriodDay;
  final CyclePhase? phase;
  final int dayInCycle;
  final bool hasStarted;

  factory CycleStatus.fromJson(Map<String, dynamic> json) => CycleStatus(
        daysUntil: (json['daysUntil'] as num?)?.toInt() ?? 0,
        nextPeriodDate: json['nextPeriodDate'] == null
            ? null
            : DateTime.parse(json['nextPeriodDate'] as String),
        isPeriodDay: json['isPeriodDay'] as bool? ?? false,
        phase: json['phase'] == null
            ? null
            : CyclePhase.fromServer(json['phase'] as String),
        dayInCycle: (json['dayInCycle'] as num?)?.toInt() ?? 0,
        hasStarted: json['hasStarted'] as bool? ?? false,
      );
}

@immutable
class CycleDay {
  const CycleDay({
    required this.date,
    required this.phase,
    required this.dayInCycle,
    required this.isFuture,
    required this.isToday,
  });

  final DateTime date;
  final CyclePhase? phase;
  final int dayInCycle;
  final bool isFuture;
  final bool isToday;

  factory CycleDay.fromJson(Map<String, dynamic> json) => CycleDay(
        date: DateTime.parse(json['date'] as String),
        phase: json['phase'] == null
            ? null
            : CyclePhase.fromServer(json['phase'] as String),
        dayInCycle: (json['dayInCycle'] as num?)?.toInt() ?? 0,
        isFuture: json['isFuture'] as bool? ?? false,
        isToday: json['isToday'] as bool? ?? false,
      );
}

@immutable
class PhaseInfo {
  const PhaseInfo({
    required this.label,
    required this.description,
    required this.tips,
    required this.color,
    required this.bgColor,
    required this.icon,
  });

  final String label;
  final String description;
  final String tips;
  final int color;
  final int bgColor;
  final String icon;

  factory PhaseInfo.fromJson(Map<String, dynamic> json) => PhaseInfo(
        label: json['label'] as String? ?? '',
        description: json['description'] as String? ?? '',
        tips: json['tips'] as String? ?? '',
        color: _hex(json['color'] as String?),
        bgColor: _hex(json['bgColor'] as String?),
        icon: json['icon'] as String? ?? 'calendar',
      );

  static int _hex(String? raw) {
    if (raw == null || raw.isEmpty) return 0xFF8E8E93;
    return 0xFF000000 | int.parse(raw.replaceFirst('#', ''), radix: 16);
  }
}
