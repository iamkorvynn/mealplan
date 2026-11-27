import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/utils/category_guesser.dart';

void main() {
  group('CategoryGuesser extended keywords', () {
    test('categorizes fresh herbs and plant-based dairy alternatives', () {
      expect(CategoryGuesser.guess('Fresh rosemary'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Chopped chives'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Mint leaves'), GroceryCategory.produce);
      expect(CategoryGuesser.guess('Oat milk'), GroceryCategory.dairy);
      expect(CategoryGuesser.guess('Unsweetened almond milk'), GroceryCategory.dairy);
    });

    test('categorizes proteins, condiments, and bakery items', () {
      expect(CategoryGuesser.guess('Firm tofu'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Pan-seared scallops'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Rainbow trout'), GroceryCategory.meat);
      expect(CategoryGuesser.guess('Basil pesto'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Sriracha sauce'), GroceryCategory.pantry);
      expect(CategoryGuesser.guess('Sesame bagel'), GroceryCategory.pantry);
    });
  });
}
