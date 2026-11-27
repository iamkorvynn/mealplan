import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/grocery_list_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('GroceryListScreen item edit, delete, and clear actions', () {
    testWidgets('edits item quantity and removes item via icons', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addManualGroceryItem(
        name: 'Rice',
        quantity: 1,
        unit: 'kg',
        category: GroceryCategory.pantry,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => GroceryListScreen(controller: controller),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Edit item'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity'),
        '3',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('3 kg'), findsOneWidget);
      expect(controller.groceryItems.single.isEdited, isTrue);

      await tester.tap(find.byTooltip('Remove item'));
      await tester.pump();
      expect(controller.groceryItems, isEmpty);
    });

    testWidgets('clears all items after confirmation', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addManualGroceryItem(
        name: 'Milk',
        quantity: 1,
        unit: 'L',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => GroceryListScreen(controller: controller),
          ),
        ),
      );

      await tester.tap(find.text('Clear All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Clear'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.groceryItems, isEmpty);
    });
  });
}
