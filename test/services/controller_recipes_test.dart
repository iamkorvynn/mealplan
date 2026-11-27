import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  late MealPlanController controller;

  setUp(() async {
    controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
  });

  group('MealPlanController Recipes', () {
    test('adds, updates, favorites, filters, and deletes recipes', () async {
      final Recipe pasta = await controller.addRecipe(
        name: 'Tomato Pasta',
        mealType: MealType.dinner,
        prepTimeMinutes: 25,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Tomato',
            quantity: 3,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
        ],
        notes: 'Boil al dente',
      );
      await controller.addRecipe(
        name: 'Berry Smoothie',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Blueberry',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.produce,
          ),
        ],
      );

      expect(controller.recipes.length, 2);

      await controller.toggleRecipeFavorite(pasta);
      expect(
        controller.filterRecipes(favoritesOnly: true).single.name,
        'Tomato Pasta',
      );

      expect(
        controller.filterRecipes(query: 'blue').single.name,
        'Berry Smoothie',
      );
      expect(
        controller.filterRecipes(mealType: MealType.breakfast).single.name,
        'Berry Smoothie',
      );

      await controller.updateRecipe(
        pasta.copyWith(name: 'Roasted Tomato Pasta'),
      );
      expect(
        controller.recipesById[pasta.id]?.name,
        'Roasted Tomato Pasta',
      );

      await controller.deleteRecipe(pasta.id);
      expect(controller.recipes.length, 1);
    });
  });
}
