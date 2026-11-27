import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/quantity_formatter.dart';

void main() {
  group('QuantityFormatter formatting and parsing matrix', () {
    const Map<double, String> formatCases = <double, String>{
      0: '0',
      1: '1',
      2.5: '2.5',
      0.25: '0.25',
      0.75: '0.75',
      3.125: '3.13',
      100: '100',
    };

    for (final MapEntry<double, String> entry in formatCases.entries) {
      test('formats ${entry.key} as "${entry.value}"', () {
        expect(QuantityFormatter.format(entry.key), entry.value);
      });
    }

    const Map<String, double> parseCases = <String, double>{
      '5': 5.0,
      '0.5': 0.5,
      '1/4': 0.25,
      '2/5': 0.4,
      '3 1/2': 3.5,
    };

    for (final MapEntry<String, double> entry in parseCases.entries) {
      test('parses "${entry.key}" as ${entry.value}', () {
        expect(QuantityFormatter.parse(entry.key), entry.value);
      });
    }
  });
}
