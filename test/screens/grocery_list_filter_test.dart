import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/grocery_list_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('GroceryListScreen filter and check-all', () {
    testWidgets('filters by text, hides bought items, and toggles check-all', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addManualGroceryItem(
        name: 'Spinach',
        quantity: 1,
        unit: 'bag',
        category: GroceryCategory.produce,
      );
      await controller.addManualGroceryItem(
        name: 'Oats',
        quantity: 2,
        unit: 'cup',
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

      await tester.enterText(find.byType(TextField), 'spin');
      await tester.pump();
      expect(find.text('Spinach'), findsOneWidget);
      expect(find.text('Oats'), findsNothing);

      await tester.tap(find.byTooltip('Clear filter'));
      await tester.pump();
      expect(find.text('Oats'), findsOneWidget);

      await tester.tap(find.text('Check All'));
      await tester.pump();
      expect(controller.checkedGroceryCount, 2);

      await tester.tap(find.text('Hide bought'));
      await tester.pump();
      expect(find.text('No matching items'), findsOneWidget);

      await tester.tap(find.text('Uncheck All'));
      await tester.pump();
      expect(controller.checkedGroceryCount, 0);
      expect(find.text('Spinach'), findsOneWidget);
    });
  });
}
