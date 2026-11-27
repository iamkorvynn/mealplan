import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/validators.dart';

void main() {
  group('Validators edge cases', () {
    test('requiredText uses custom fieldName in error message', () {
      expect(
        Validators.requiredText(null, fieldName: 'Ingredient'),
        'Ingredient is required',
      );
    });

    test('positiveInt accepts exact min and max boundaries', () {
      expect(Validators.positiveInt('1', min: 1, max: 24), isNull);
      expect(Validators.positiveInt('24', min: 1, max: 24), isNull);
    });

    test('positiveInt rejects whitespace-only and decimal strings', () {
      expect(Validators.positiveInt('   ', fieldName: 'Servings'), 'Servings is required');
      expect(Validators.positiveInt('2.5'), 'Enter a whole number');
    });

    test('optionalNonNegativeInt accepts 0 and 1440 boundaries', () {
      expect(Validators.optionalNonNegativeInt('0', max: 1440), isNull);
      expect(Validators.optionalNonNegativeInt('1440', max: 1440), isNull);
    });

    test('optionalNonNegativeInt rejects negative and out-of-range values', () {
      expect(
        Validators.optionalNonNegativeInt('-5', fieldName: 'Prep'),
        'Prep must be 0–1440',
      );
      expect(
        Validators.optionalNonNegativeInt('1441', fieldName: 'Prep'),
        'Prep must be 0–1440',
      );
    });

    test('positiveQuantity accepts fractions and mixed fractions', () {
      expect(Validators.positiveQuantity('1/4'), isNull);
      expect(Validators.positiveQuantity('2 3/4'), isNull);
      expect(Validators.positiveQuantity('0.01'), isNull);
    });

    test('positiveQuantity rejects invalid text and zero fractions', () {
      expect(Validators.positiveQuantity('0/2'), 'Enter > 0');
      expect(Validators.positiveQuantity('1/0'), 'Enter > 0');
      expect(Validators.positiveQuantity('many'), 'Enter > 0');
    });
  });
}
