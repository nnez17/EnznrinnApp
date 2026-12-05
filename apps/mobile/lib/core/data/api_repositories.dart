import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/network/api_client.dart';

/// Data-layer access to the unchanged Go API. One method per endpoint.
class TransactionsApi {
  TransactionsApi(this._client);
  final ApiClient _client;

  Future<List<Transaction>> list() async {
    final data = await _client.get<List<dynamic>>('/transactions');
    return data
        .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// Server-filtered history page with totals (no client aggregation).
  Future<HistoryPage> history({String? type, String? user}) async {
    final data = await _client.get<Map<String, dynamic>>(
      '/transactions/history',
      query: {'type': ?type, 'user': ?user},
    );
    return HistoryPage.fromJson(data);
  }

  Future<Transaction> create({
    required UserName user,
    required TransactionType type,
    required int amount,
    required String note,
    DateTime? date,
  }) async {
    final data = await _client.post<Map<String, dynamic>>('/transactions', {
      'user': user.label,
      'type': type.wire,
      'amount': amount,
      'note': note,
      'transactionDate': (date ?? DateTime.now()).toUtc().toIso8601String(),
    });
    return Transaction.fromJson(data);
  }

  Future<Transaction> update(
    String id, {
    UserName? user,
    TransactionType? type,
    int? amount,
    String? note,
  }) async {
    final data = await _client.put<Map<String, dynamic>>('/transactions/$id', {
      if (user != null) 'user': user.label,
      if (type != null) 'type': type.wire,
      'amount': ?amount,
      'note': ?note,
    });
    return Transaction.fromJson(data);
  }

  Future<void> remove(String id) => _client.delete('/transactions/$id');
}

class BalanceApi {
  BalanceApi(this._client);
  final ApiClient _client;

  Future<Balance> get() async {
    final data = await _client.get<Map<String, dynamic>>('/balance');
    return Balance.fromJson(data);
  }
}

/// The savings home payload: balance + recent transactions + target +
/// wishlist + diary in a single request.
class DashboardApi {
  DashboardApi(this._client);
  final ApiClient _client;

  Future<Dashboard> get({int recent = 10}) async {
    final data = await _client.get<Map<String, dynamic>>(
      '/dashboard',
      query: {'recent': recent},
    );
    return Dashboard.fromJson(data);
  }
}

class TargetsApi {
  TargetsApi(this._client);
  final ApiClient _client;

  Future<List<SavingsTarget>> list() async {
    final data = await _client.get<List<dynamic>>('/targets');
    return data
        .map((e) => SavingsTarget.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<SavingsTarget> create({
    required int targetAmount,
    required DateTime deadline,
    String? id,
  }) async {
    final data = await _client.post<Map<String, dynamic>>('/targets', {
      'id': ?id,
      'targetAmount': targetAmount,
      'deadline': deadline.toUtc().toIso8601String(),
    });
    return SavingsTarget.fromJson(data);
  }

  Future<SavingsTarget> update(
    String id, {
    int? targetAmount,
    DateTime? deadline,
  }) async {
    final data = await _client.put<Map<String, dynamic>>('/targets/$id', {
      'targetAmount': ?targetAmount,
      if (deadline != null) 'deadline': deadline.toUtc().toIso8601String(),
    });
    return SavingsTarget.fromJson(data);
  }

  Future<void> remove(String id) => _client.delete('/targets/$id');
}

class WishlistApi {
  WishlistApi(this._client);
  final ApiClient _client;

  Future<List<WishlistItem>> list() async {
    final data = await _client.get<List<dynamic>>('/wishlist');
    return data
        .map((e) => WishlistItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<WishlistItem> create({
    required String id,
    required String name,
    required Priority priority,
    required UserName user,
    int? price,
    String? notes,
  }) async {
    final data = await _client.post<Map<String, dynamic>>('/wishlist', {
      'id': id,
      'name': name,
      'priority': priority.wire,
      'isAchieved': false,
      'user': user.label,
      'price': ?price,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return WishlistItem.fromJson(data);
  }

  Future<void> update(String id, {bool? isAchieved}) async {
    await _client.put<Map<String, dynamic>>('/wishlist/$id', {
      'isAchieved': ?isAchieved,
    });
  }

  Future<void> remove(String id) => _client.delete('/wishlist/$id');
}

class DiaryApi {
  DiaryApi(this._client);
  final ApiClient _client;

  Future<List<DiaryEntry>> list() async {
    final data = await _client.get<List<dynamic>>('/diary');
    return data
        .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// Backend enforces one entry per day: the same date updates in place.
  Future<DiaryEntry> save({
    required DateTime date,
    required String content,
    required UserName user,
    MoodType? mood,
  }) async {
    final data = await _client.post<Map<String, dynamic>>('/diary', {
      'date': date.toUtc().toIso8601String(),
      'content': content,
      'user': user.label,
      if (mood != null) 'mood': mood.wire,
    });
    return DiaryEntry.fromJson(data);
  }

  Future<void> update(String id, {String? content, MoodType? mood}) async {
    await _client.put<Map<String, dynamic>>('/diary/$id', {
      'content': ?content,
      if (mood != null) 'mood': mood.wire,
    });
  }

  Future<void> remove(String id) => _client.delete('/diary/$id');
}

class CycleApi {
  CycleApi(this._client);
  final ApiClient _client;

  /// `null` when the cycle has not been configured yet.
  Future<CycleData?> get() async {
    final data = await _client.get<dynamic>('/cycle');
    if (data is! Map<String, dynamic>) return null;
    return CycleData.fromJson(data);
  }

  Future<CycleData> save(CycleData data) async {
    final saved = await _client.put<Map<String, dynamic>>(
      '/cycle',
      data.toJson(),
    );
    return CycleData.fromJson(saved);
  }

  Future<void> reset() => _client.delete('/cycle');

  /// Derived month view (status, grid, phase copy). `null` = not configured.
  Future<CycleOverview?> overview({int? year, int? month}) async {
    final data = await _client.get<dynamic>(
      '/cycle/overview',
      query: {
        'year': ?year?.toString(),
        'month': ?month?.toString(),
      },
    );
    if (data is! Map<String, dynamic>) return null;
    return CycleOverview.fromJson(data);
  }
}
