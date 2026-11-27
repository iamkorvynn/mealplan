import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/quantity_formatter.dart';

void main() {
  group('QuantityFormatter edge cases', () {
    test('format treats near-integer floating point noise as integer', () {
      expect(QuantityFormatter.format(2.00001), '2');
      expect(QuantityFormatter.format(2.99999), '3');
      expect(QuantityFormatter.format(0.00001), '0');
    });

    test('format handles negative infinity and small fractions', () {
      expect(QuantityFormatter.format(double.negativeInfinity), '0');
      expect(QuantityFormatter.format(0.125), '0.13');
      expect(QuantityFormatter.format(0.1), '0.1');
    });

    test('parse supports negative numbers and negative mixed fractions', () {
      expect(QuantityFormatter.parse('-2'), -2.0);
      expect(QuantityFormatter.parse('-1 1/2'), -1.5);
      expect(QuantityFormatter.parse('1/3'), closeTo(0.3333, 0.001));
    });

    test('parse rejects malformed slash expressions', () {
      expect(QuantityFormatter.parse('1/2/3'), isNull);
      expect(QuantityFormatter.parse('/2'), isNull);
      expect(QuantityFormatter.parse('2/'), isNull);
      expect(QuantityFormatter.parse('NaN'), isNull);
      expect(QuantityFormatter.parse('Infinity'), isNull);
    });
  });
}
