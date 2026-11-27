import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/home_shell.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('HomeShell grocery badge', () {
    testWidgets('displays remaining grocery count badge and updates when checked', (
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
        category: GroceryCategory.dairy,
      );
      await controller.addManualGroceryItem(
        name: 'Eggs',
        quantity: 6,
        unit: 'pcs',
        category: GroceryCategory.dairy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: HomeShell(controller: controller),
        ),
      );

      expect(find.text('2'), findsOneWidget);

      await controller.toggleGroceryItemChecked(controller.groceryItems.first);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);
    });
  });
}
