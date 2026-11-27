import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser', () {
    test('identifies produce items accurately', () {
      expect(CategoryGuesser.guess('Tomato'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('fresh spinach'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Red Onion'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('cherry tomatoes'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Garlic cloves'), GroceryCategory.produce);
    });

    test('identifies dairy items accurately', () {
      expect(CategoryGuesser.guess('Whole Milk'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Cheddar Cheese'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Eggs'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Unsalted butter'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Greek yogurt'), GroceryCategory.dairy);
    });

    test('identifies meat and seafood items accurately', () {
      expect(CategoryGuesser.guess('Chicken breast'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Atlantic salmon'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Ground beef'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Shrimp'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Smoked bacon'), GroceryCategory.meat);
    });

    test('identifies pantry staples accurately', () {
      expect(CategoryGuesser.guess('Olive oil'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Basmati rice'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('All-purpose flour'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Black beans'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Soy sauce'), GroceryCategory.pantry);
    });

    test('falls back to GroceryCategory.other for unknown or blank inputs', () {
      expect(CategoryGuesser.guess(''), GroceryCategory.other);
      expect(CategoryGuesser.guess('   '), GroceryCategory.other);
      expect(CategoryGuesser.guess('Parchment paper'), GroceryCategory.other);
      expect(CategoryGuesser.guess('Sparkling water'), GroceryCategory.other);
    });
  });
}
