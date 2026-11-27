import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/validators.dart';

void main() {
  group('Validators', () {
    test('requiredText rejects null, empty, and whitespace-only values', () {
      expect(Validators.requiredText(null), isNotNull);
      expect(Validators.requiredText(''), isNotNull);
      expect(Validators.requiredText('   '), isNotNull);
      expect(
        Validators.requiredText('', fieldName: 'Recipe name'),
        'Recipe name is required',
      );
      expect(Validators.requiredText('Pasta'), isNull);
    });

    test('positiveInt validates range and integer parsing', () {
      expect(Validators.positiveInt(''), isNotNull);
      expect(Validators.positiveInt('abc'), 'Enter a whole number');
      expect(Validators.positiveInt('0', min: 1, max: 24), isNotNull);
      expect(Validators.positiveInt('25', min: 1, max: 24), isNotNull);
      expect(Validators.positiveInt('4', min: 1, max: 24), isNull);
    });

    test('optionalNonNegativeInt permits blank and 0..max values', () {
      expect(Validators.optionalNonNegativeInt(null), isNull);
      expect(Validators.optionalNonNegativeInt('  '), isNull);
      expect(Validators.optionalNonNegativeInt('0'), isNull);
      expect(Validators.optionalNonNegativeInt('45'), isNull);
      expect(Validators.optionalNonNegativeInt('-1'), isNotNull);
      expect(Validators.optionalNonNegativeInt('2000', max: 1440), isNotNull);
      expect(Validators.optionalNonNegativeInt('12.5'), 'Enter a whole number');
    });

    test('positiveQuantity accepts decimals and fractions > 0', () {
      expect(Validators.positiveQuantity(''), 'Qty required');
      expect(Validators.positiveQuantity('0'), 'Enter > 0');
      expect(Validators.positiveQuantity('-1'), 'Enter > 0');
      expect(Validators.positiveQuantity('1/2'), isNull);
      expect(Validators.positiveQuantity('1 1/4'), isNull);
      expect(Validators.positiveQuantity('2.5'), isNull);
    });
  });
}
