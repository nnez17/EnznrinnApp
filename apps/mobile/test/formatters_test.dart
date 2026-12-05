import 'package:enznrinn/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('currency', () {
    test('formats rupiah without decimals', () {
      expect(formatCurrency(1500000), 'Rp 1.500.000');
    });

    test('formats thousands while typing', () {
      expect(formatNumberInput('1500000'), '1.500.000');
      expect(formatNumberInput('abc'), '');
    });

    test('parses formatted input back to int', () {
      expect(parseFormattedNumber('1.500.000'), 1500000);
      expect(parseFormattedNumber(''), 0);
    });
  });

  group('dates', () {
    test('dateKey is zero padded local yyyy-MM-dd', () {
      expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('daysUntil ignores time of day', () {
      final deadline = DateTime.now().add(const Duration(days: 2));
      expect(daysUntil(deadline), 2);
    });
  });
}
