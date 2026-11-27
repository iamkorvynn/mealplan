import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/ingredient_normalizer.dart';

void main() {
  group('IngredientNormalizer edge cases', () {
    test('collapses tabs and newlines into single spaces', () {
      expect(
        IngredientNormalizer.normalizeName('Red\t\tBell\nPepper'),
        'red bell pepper',
      );
      expect(
        IngredientNormalizer.normalizeUnit('  Fl\t Oz  '),
        'fl oz',
      );
    });

    test('formatDisplayName preserves mixed-case words and title-cases lowercase', () {
      expect(
        IngredientNormalizer.formatDisplayName('extra   virgin   olive   oil'),
        'Extra virgin olive oil',
      );
      expect(
        IngredientNormalizer.formatDisplayName('Parmigiano Reggiano'),
        'Parmigiano Reggiano',
      );
    });

    test('aggregationKey differentiates unit vs unitless items', () {
      expect(
        IngredientNormalizer.aggregationKey('Egg', 'pcs'),
        isNot(IngredientNormalizer.aggregationKey('Egg', '')),
      );
    });
  });
}
