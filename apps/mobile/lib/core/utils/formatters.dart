import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// id_ID month/day names are not bundled with intl: load them once at startup.
Future<void> initializeFormatters() => initializeDateFormatting('id_ID');

final NumberFormat _currency =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final NumberFormat _number = NumberFormat.decimalPattern('id_ID');

String formatCurrency(num amount) => _currency.format(amount);

String formatNumber(num amount) => _number.format(amount);

/// Formats digits with thousand separators while typing (no currency symbol).
String formatNumberInput(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';
  return _number.format(int.parse(digits));
}

int parseFormattedNumber(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return 0;
  return int.tryParse(digits) ?? 0;
}

// ── Dates ──

final DateFormat _date = DateFormat('dd MMM yyyy', 'id_ID');
final DateFormat _dateTime = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
final DateFormat _shortDate = DateFormat('dd/MM/yyyy', 'id_ID');
final DateFormat _longDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
final DateFormat _month = DateFormat('MMMM', 'id_ID');

String formatDate(DateTime date) => _date.format(date);
String formatDateTime(DateTime date) => _dateTime.format(date);
String formatShortDate(DateTime date) => _shortDate.format(date);
String formatLongDate(DateTime date) => _longDate.format(date);
String formatMonthYear(DateTime date) => _monthYear.format(date);
String formatMonthName(DateTime date) => _month.format(date);

/// Midnight-normalised date.
DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// `yyyy-MM-dd` key in local time (diary grouping).
String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

int daysUntil(DateTime deadline) =>
    dayOnly(deadline).difference(dayOnly(DateTime.now())).inDays;

int daysSince(DateTime date) =>
    dayOnly(DateTime.now()).difference(dayOnly(date)).inDays;

String generateId() =>
    '${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond}';
