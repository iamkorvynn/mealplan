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

  group('MealPlanController cross-week and recipe sync', () {
    test('moving a meal across weeks updates both weeks grocery lists', () async {
      final Recipe soup = await controller.addRecipe(
        name: 'Tomato Soup',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Tomato',
            quantity: 4,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
        ],
      );
      final PlannedMeal meal = await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.lunch,
        recipeId: soup.id,
      );
      expect(controller.groceryItems.length, 1);

      await controller.movePlannedMeal(
        meal: meal,
        targetDateKey: '2026-12-01',
        targetMealType: MealType.dinner,
      );

      expect(controller.groceryItems, isEmpty);
      await controller.goToNextWeek();
      expect(controller.groceryItems.single.normalizedName, 'tomato');
      expect(controller.groceryItems.single.quantity, 4);
    });

    test('editing a recipe updates current week grocery list while keeping check-off', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Rice Bowl',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Rice',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-25',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );
      await controller.toggleGroceryItemChecked(controller.groceryItems.single);

      await controller.updateRecipe(
        rec.copyWith(
          ingredients: const <Ingredient>[
            Ingredient(
              name: 'Rice',
              quantity: 2,
              unit: 'cup',
              category: GroceryCategory.pantry,
            ),
            Ingredient(
              name: 'Avocado',
              quantity: 1,
              unit: 'pcs',
              category: GroceryCategory.produce,
            ),
          ],
        ),
      );

      expect(controller.groceryItems.length, 2);
      final GroceryItem rice = controller.groceryItems.firstWhere(
        (GroceryItem i) => i.normalizedName == 'rice',
      );
      expect(rice.quantity, 2);
      expect(rice.isChecked, isTrue);
    });

    test('deleting a recipe preserves planned meal title and drops its ingredients', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Beef Tacos',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Beef',
            quantity: 300,
            unit: 'g',
            category: GroceryCategory.meat,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-26',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );
      expect(controller.groceryItems.length, 1);

      await controller.deleteRecipe(rec.id);
      final PlannedMeal? meal = controller.mealForSlot(
        '2026-11-26',
        MealType.dinner,
      );
      expect(meal, isNotNull);
      expect(meal!.isCustom, isTrue);
      expect(meal.customTitle, 'Beef Tacos');
      expect(controller.groceryItems, isEmpty);
    });

    test('moving meal to same slot is a no-op', () async {
      final PlannedMeal meal = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: 'Apple',
      );
      await controller.movePlannedMeal(
        meal: meal,
        targetDateKey: '2026-11-27',
        targetMealType: MealType.snack,
      );
      expect(
        controller.mealForSlot('2026-11-27', MealType.snack)?.id,
        meal.id,
      );
    });
  });
}
