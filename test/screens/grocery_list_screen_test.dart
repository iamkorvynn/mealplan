import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/grocery_list_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  Future<MealPlanController> createController() async {
    final MealPlanController controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
    return controller;
  }

  group('GroceryListScreen', () {
    testWidgets('shows empty state and allows adding a manual item', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => GroceryListScreen(controller: controller),
          ),
        ),
      );

      expect(find.text('Grocery list is empty'), findsOneWidget);

      await tester.tap(find.text('Add Item').first);
      await tester.pump();
      await tester.pump();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Item name'),
        'Bananas',
      );
      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Bananas'), findsOneWidget);
      expect(find.text('0 of 1 bought'), findsOneWidget);
    });

    testWidgets('groups auto-generated items by category and toggles check-off', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Chicken Bowl',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Chicken',
            quantity: 400,
            unit: 'g',
            category: GroceryCategory.meat,
          ),
          Ingredient(
            name: 'Spinach',
            quantity: 100,
            unit: 'g',
            category: GroceryCategory.produce,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => GroceryListScreen(controller: controller),
          ),
        ),
      );

      expect(find.text('Produce'), findsOneWidget);
      expect(find.text('Meat & Seafood'), findsOneWidget);
      expect(find.text('0 of 2 bought'), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      await tester.pump();

      expect(find.text('1 of 2 bought'), findsOneWidget);
      expect(find.text('Clear Checked'), findsOneWidget);
    });
  });
}
