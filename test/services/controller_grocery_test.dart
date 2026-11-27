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

  group('MealPlanController Auto Grocery List', () {
    test('auto-generates and updates grocery list when meals are planned or removed', () async {
      final Recipe salad = await controller.addRecipe(
        name: 'Greek Salad',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Tomato',
            quantity: 2,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
          Ingredient(
            name: 'Feta',
            quantity: 100,
            unit: 'g',
            category: GroceryCategory.dairy,
          ),
        ],
      );

      final PlannedMeal m1 = await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.lunch,
        recipeId: salad.id,
        servings: 2,
      );
      expect(controller.totalGroceryCount, 2);

      await controller.addPlannedMeal(
        dateKey: '2026-11-26',
        mealType: MealType.dinner,
        recipeId: salad.id,
        servings: 4,
      );

      final GroceryItem tomato = controller.groceryItems.firstWhere(
        (GroceryItem i) => i.normalizedName == 'tomato',
      );
      // 2 pcs (2 serv) + 4 pcs (4 serv) = 6 pcs
      expect(tomato.quantity, 6);
      expect(tomato.contributions.length, 2);

      await controller.deletePlannedMeal(m1);
      final GroceryItem tomatoAfterDelete = controller.groceryItems.firstWhere(
        (GroceryItem i) => i.normalizedName == 'tomato',
      );
      expect(tomatoAfterDelete.quantity, 4);
    });

    test('supports checking, editing, manual adding, clearing checked, and regenerating', () async {
      final Recipe soup = await controller.addRecipe(
        name: 'Soup',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Carrot',
            quantity: 3,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-25',
        mealType: MealType.dinner,
        recipeId: soup.id,
      );

      await controller.addManualGroceryItem(
        name: 'Paper Towels',
        quantity: 2,
        unit: 'roll',
      );
      expect(controller.totalGroceryCount, 2);

      final GroceryItem carrot = controller.groceryItems.firstWhere(
        (GroceryItem i) => i.normalizedName == 'carrot',
      );
      await controller.updateGroceryItemQuantity(
        item: carrot,
        newQuantity: 10,
      );
      await controller.toggleGroceryItemChecked(
        controller.groceryItems.firstWhere(
          (GroceryItem i) => i.normalizedName == 'paper towels',
        ),
      );
      expect(controller.checkedGroceryCount, 1);

      await controller.clearCheckedGroceryItems();
      expect(controller.totalGroceryCount, 1);
      expect(controller.groceryItems.single.quantity, 10);
      expect(controller.groceryItems.single.isEdited, isTrue);

      await controller.regenerateGroceryList(preserveEdits: false);
      expect(controller.groceryItems.single.quantity, 3);
      expect(controller.groceryItems.single.isEdited, isFalse);

      await controller.clearAllGroceryItems();
      expect(controller.groceryItems, isEmpty);
    });
  });
}
