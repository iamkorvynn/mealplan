import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser edge cases', () {
    test('matches case-insensitive and padded ingredient names', () {
      expect(CategoryGuesser.guess('  AVOCADO  '), GroceryCategory.produce);
      expect(CategoryGuesser.guess('  MOZZARELLA '), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('  TURKEY  '), GroceryCategory.meat);
      expect(CategoryGuesser.guess('  PAPRIKA '), GroceryCategory.pantry);
    });

    test('handles multi-word and pluralized ingredient descriptions', () {
      expect(CategoryGuesser.guess('Sweet potatoes'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Green bell peppers'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Sour cream'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Ground beef'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Brown sugar'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Tomato paste'), GroceryCategory.pantry);
    });

    test('returns other for non-food household items', () {
      expect(CategoryGuesser.guess('Aluminum foil'), GroceryCategory.other);
      expect(CategoryGuesser.guess('Dishwashing liquid'), GroceryCategory.other);
    });
  });
}
