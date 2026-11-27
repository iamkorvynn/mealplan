import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/ingredient_normalizer.dart';

void main() {
  group('IngredientNormalizer', () {
    test('normalizeName trims, lowercases, and collapses internal whitespace', () {
      expect(IngredientNormalizer.normalizeName('  Garlic  '), 'garlic');
      expect(
        IngredientNormalizer.normalizeName('  CHERRY   Tomatoes '),
        'cherry tomatoes',
      );
      expect(IngredientNormalizer.normalizeName(''), '');
    });

    test('normalizeUnit trims, lowercases, and collapses whitespace', () {
      expect(IngredientNormalizer.normalizeUnit('  TBSP '), 'tbsp');
      expect(IngredientNormalizer.normalizeUnit('Fl   Oz'), 'fl oz');
    });

    test('formatDisplayName capitalizes lowercase inputs and trims spaces', () {
      expect(
        IngredientNormalizer.formatDisplayName('  olive   oil  '),
        'Olive oil',
      );
      expect(
        IngredientNormalizer.formatDisplayName('  Greek Yogurt  '),
        'Greek Yogurt',
      );
      expect(IngredientNormalizer.formatDisplayName('   '), '');
    });

    test('aggregationKey matches equivalent names and units regardless of case', () {
      final String a = IngredientNormalizer.aggregationKey('  Tomato ', 'Pcs');
      final String b = IngredientNormalizer.aggregationKey('tomato', ' pcs ');
      final String c = IngredientNormalizer.aggregationKey('tomato', 'g');
      expect(a, b);
      expect(a, isNot(c));
    });
  });
}
