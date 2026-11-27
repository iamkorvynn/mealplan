import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/validators.dart';

void main() {
  group('Validators input matrix', () {
    const List<String> validQuantities = <String>[
      '1',
      '0.5',
      '2.75',
      '1/2',
      '1 1/2',
    ];
    for (final String q in validQuantities) {
      test('positiveQuantity accepts "$q"', () {
        expect(Validators.positiveQuantity(q), isNull);
      });
    }

    const List<String?> invalidQuantities = <String?>[
      null,
      '',
      '  ',
      '0',
      '-2',
    ];
    for (final String? q in invalidQuantities) {
      test('positiveQuantity rejects "$q"', () {
        expect(Validators.positiveQuantity(q), isNotNull);
      });
    }
  });
}
