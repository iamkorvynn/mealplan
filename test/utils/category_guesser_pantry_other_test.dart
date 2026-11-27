import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser pantry and other matrix', () {
    const List<String> pantryItems = <String>[
      'Pearl barley',
      'Dried chickpeas',
      'Ground cinnamon',
      'Coconut milk',
      'Red lentils',
      'Rolled oats',
      'White quinoa',
      'Apple cider vinegar',
    ];

    const List<String> otherItems = <String>[
      'Baking parchment',
      'Paper napkins',
      'Ice cubes',
      'Toothpicks',
    ];

    for (final String item in pantryItems) {
      test('classifies "$item" as pantry', () {
        expect(CategoryGuesser.guess(item), GroceryCategory.pantry);
      });
    }

    for (final String item in otherItems) {
      test('classifies "$item" as other', () {
        expect(CategoryGuesser.guess(item), GroceryCategory.other);
      });
    }
  });
}
