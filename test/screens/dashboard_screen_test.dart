import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/dashboard_screen.dart';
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

  group('DashboardScreen', () {
    testWidgets('shows empty state metrics and quick action navigation', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      int? navigatedTab;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onNavigateTab: (int idx) => navigatedTab = idx,
            ),
          ),
        ),
      );

      expect(find.text('Your Kitchen Hub'), findsOneWidget);
      expect(find.text('Day 5 of 7'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0/28 slots'), findsOneWidget);
      expect(find.text('No items yet'), findsOneWidget);
      expect(find.text('Plan breakfast'), findsOneWidget);
      expect(find.text('8:00 AM'), findsOneWidget);

      await tester.tap(find.text('View Grocery List'));
      await tester.pump();
      expect(navigatedTab, 3);

      await tester.tap(find.text('Plan Today'));
      await tester.pump();
      expect(navigatedTab, 1);
    });

    testWidgets('reflects planned meals and grocery progress accurately', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Avocado Toast',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Avocado',
            quantity: 1,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
          Ingredient(
            name: 'Bread',
            quantity: 2,
            unit: 'slice',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.breakfast,
        recipeId: rec.id,
      );
      await controller.toggleGroceryItemChecked(controller.groceryItems.first);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onNavigateTab: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Avocado Toast'), findsOneWidget);
      expect(find.text('1/28 slots'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('1 items left'), findsOneWidget);
    });
  });
}
