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

  group('MealPlanController grocery sync and grouping', () {
    test('keeps different units of the same ingredient on separate lines', () async {
      final Recipe r1 = await controller.addRecipe(
        name: 'Bread',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Flour',
            quantity: 2,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      final Recipe r2 = await controller.addRecipe(
        name: 'Sauce',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'flour',
            quantity: 30,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        recipeId: r1.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.dinner,
        recipeId: r2.id,
      );

      expect(controller.groceryItems.length, 2);
      expect(
        controller.groupedGroceryItems[GroceryCategory.pantry]?.length,
        2,
      );
    });

    test('deleteGroceryItem removes individual item cleanly', () async {
      await controller.addManualGroceryItem(
        name: 'Milk',
        quantity: 1,
        unit: 'L',
      );
      await controller.addManualGroceryItem(
        name: 'Tea',
        quantity: 1,
        unit: 'box',
      );
      expect(controller.totalGroceryCount, 2);

      await controller.deleteGroceryItem(controller.groceryItems.first.id);
      expect(controller.totalGroceryCount, 1);
    });

    test('updateGroceryItemQuantity changes unit and category and sets isEdited', () async {
      await controller.addManualGroceryItem(
        name: 'Tomato',
        quantity: 2,
        unit: 'pcs',
        category: GroceryCategory.other,
      );
      final GroceryItem item = controller.groceryItems.single;
      await controller.updateGroceryItemQuantity(
        item: item,
        newQuantity: 500,
        newUnit: 'g',
        newCategory: GroceryCategory.produce,
      );
      final GroceryItem updated = controller.groceryItems.single;
      expect(updated.quantity, 500);
      expect(updated.unit, 'g');
      expect(updated.category, GroceryCategory.produce);
      expect(updated.isEdited, isTrue);
    });

    test('addManualGroceryItem auto-guesses category when omitted', () async {
      await controller.addManualGroceryItem(
        name: 'Salmon Fillet',
        quantity: 2,
        unit: 'pcs',
      );
      expect(controller.groceryItems.single.category, GroceryCategory.meat);
    });
  });
}
