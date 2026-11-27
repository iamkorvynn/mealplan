import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/shopping_mode_screen.dart';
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

  group('ShoppingModeScreen edge cases', () {
    testWidgets('shows empty state when grocery list has zero items', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      expect(find.text('Nothing left to buy'), findsOneWidget);
      expect(find.text('0 of 0 bought'), findsOneWidget);
    });

    testWidgets('shows 100% when all items are checked', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addManualGroceryItem(
        name: 'Coffee',
        quantity: 1,
        unit: 'bag',
      );
      await controller.setAllGroceryItemsChecked(true);

      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      expect(find.text('1 of 1 bought'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Bought (1)'), findsOneWidget);
    });

    testWidgets('tapping a bought item moves it back to To Buy', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addManualGroceryItem(
        name: 'Bread',
        quantity: 1,
        unit: 'loaf',
      );
      await controller.setAllGroceryItemsChecked(true);

      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      expect(find.text('Bought (1)'), findsOneWidget);

      await tester.tap(find.text('Bread'));
      await tester.pump();
      expect(find.text('To Buy (1)'), findsOneWidget);
      expect(find.text('0 of 1 bought'), findsOneWidget);
    });

    testWidgets('Clear Checked button is hidden when 0 items are bought', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addManualGroceryItem(
        name: 'Bread',
        quantity: 1,
        unit: 'loaf',
      );

      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      expect(find.text('Clear Checked'), findsNothing);
    });

    testWidgets('Clear Checked removes bought items while leaving unbought ones', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addManualGroceryItem(
        name: 'Milk',
        quantity: 1,
        unit: 'L',
        category: GroceryCategory.dairy,
      );
      await controller.addManualGroceryItem(
        name: 'Salt',
        quantity: 1,
        unit: 'box',
        category: GroceryCategory.pantry,
      );
      await controller.toggleGroceryItemChecked(controller.groceryItems.first);

      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      await tester.tap(find.text('Clear Checked').first);
      await tester.pump();
      expect(controller.groceryItems.length, 1);
      expect(find.text('Salt'), findsOneWidget);
    });

    testWidgets('displays formatted quantity alongside item title', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addManualGroceryItem(
        name: 'Tomato',
        quantity: 3.5,
        unit: 'kg',
      );

      await tester.pumpWidget(
        MaterialApp(home: ShoppingModeScreen(controller: controller)),
      );
      expect(find.text('3.5 kg'), findsOneWidget);
    });
  });
}
