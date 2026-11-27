import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser produce matrix', () {
    const List<String> produceItems = <String>[
      'Fresh basil',
      'Broccoli florets',
      'Red cabbage',
      'Cauliflower',
      'Celery stalks',
      'Fresh cilantro',
      'English cucumber',
      'Baby kale',
      'Romaine lettuce',
      'Cremini mushroom',
      'Sweet pineapple',
      'Yellow zucchini',
    ];

    for (final String item in produceItems) {
      test('classifies "$item" as produce', () {
        expect(CategoryGuesser.guess(item), GroceryCategory.produce);
      });
    }
  });
}
