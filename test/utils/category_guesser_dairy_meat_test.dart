import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser dairy and meat matrix', () {
    const List<String> dairyItems = <String>[
      'Sharp cheddar',
      'Heavy cream',
      'Feta crumbles',
      'Plain kefir',
      'Grated parmesan',
      'Ricotta cheese',
    ];

    const List<String> meatItems = <String>[
      'Pacific cod',
      'Duck breast',
      'Pork tenderloin',
      'Jumbo prawns',
      'Sirloin steak',
      'Turkey sausage',
    ];

    for (final String item in dairyItems) {
      test('classifies "$item" as dairy', () {
        expect(CategoryGuesser.guess(item), GroceryCategory.dairy);
      });
    }

    for (final String item in meatItems) {
      test('classifies "$item" as meat', () {
        expect(CategoryGuesser.guess(item), GroceryCategory.meat);
      });
    }
  });
}
