import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/quantity_formatter.dart';

void main() {
  group('QuantityFormatter', () {
    test('format renders whole numbers without decimal point', () {
      expect(QuantityFormatter.format(2.0), '2');
      expect(QuantityFormatter.format(10.0), '10');
      expect(QuantityFormatter.format(0.0), '0');
    });

    test('format trims trailing zeroes on decimals', () {
      expect(QuantityFormatter.format(1.50), '1.5');
      expect(QuantityFormatter.format(0.25), '0.25');
      expect(QuantityFormatter.format(2.3333), '2.33');
    });

    test('format handles NaN and infinity safely', () {
      expect(QuantityFormatter.format(double.nan), '0');
      expect(QuantityFormatter.format(double.infinity), '0');
    });

    test('formatWithUnit appends trimmed unit when non-empty', () {
      expect(QuantityFormatter.formatWithUnit(2, 'cup'), '2 cup');
      expect(QuantityFormatter.formatWithUnit(1.5, '  kg  '), '1.5 kg');
      expect(QuantityFormatter.formatWithUnit(3, ''), '3');
      expect(QuantityFormatter.formatWithUnit(3, '   '), '3');
    });

    test('parse handles integers, decimals, fractions, and mixed numbers', () {
      expect(QuantityFormatter.parse('3'), 3.0);
      expect(QuantityFormatter.parse('2.5'), 2.5);
      expect(QuantityFormatter.parse('1/2'), 0.5);
      expect(QuantityFormatter.parse('3/4'), 0.75);
      expect(QuantityFormatter.parse('1 1/2'), 1.5);
      expect(QuantityFormatter.parse(' 2  1/4 '), 2.25);
    });

    test('parse returns null for empty, zero-denominator, or non-numeric input', () {
      expect(QuantityFormatter.parse(''), isNull);
      expect(QuantityFormatter.parse('   '), isNull);
      expect(QuantityFormatter.parse('1/0'), isNull);
      expect(QuantityFormatter.parse('abc'), isNull);
      expect(QuantityFormatter.parse('1 2 3'), isNull);
    });
  });
}
