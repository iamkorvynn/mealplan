import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/ingredient_normalizer.dart';

void main() {
  group('IngredientNormalizer matrix', () {
    const Map<String, String> nameCases = <String, String>{
      'Tomato': 'tomato',
      '  TOMATO  ': 'tomato',
      'Red   Onion': 'red onion',
      'Garlic\tCloves': 'garlic cloves',
      'Sea\nSalt': 'sea salt',
    };

    for (final MapEntry<String, String> entry in nameCases.entries) {
      test('normalizeName("${entry.key.replaceAll('\n', '\\n')}") -> "${entry.value}"', () {
        expect(IngredientNormalizer.normalizeName(entry.key), entry.value);
      });
    }

    const Map<String, String> displayCases = <String, String>{
      'olive oil': 'Olive oil',
      '  fresh   basil ': 'Fresh basil',
      'Greek Feta': 'Greek Feta',
      '  sea SALT ': 'sea SALT',
      '': '',
    };

    for (final MapEntry<String, String> entry in displayCases.entries) {
      test('formatDisplayName("${entry.key}") -> "${entry.value}"', () {
        expect(
          IngredientNormalizer.formatDisplayName(entry.key),
          entry.value,
        );
      });
    }
  });
}
