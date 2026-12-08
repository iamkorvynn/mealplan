import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/shopping_mode_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('ShoppingModeScreen', () {
    testWidgets('displays progress, moves checked items to Bought, and clears checked', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addManualGroceryItem(
        name: 'Apples',
        quantity: 4,
        unit: 'pcs',
        category: GroceryCategory.produce,
      );
      await controller.addManualGroceryItem(
        name: 'Milk',
        quantity: 1,
        unit: 'L',
        category: GroceryCategory.dairy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ShoppingModeScreen(controller: controller),
        ),
      );

      expect(find.text('0 of 2 bought'), findsOneWidget);
      expect(find.text('2 / 2 left'), findsOneWidget);
      expect(find.text('To Buy (2)'), findsOneWidget);

      await tester.tap(find.text('Apples'));
      await tester.pump();
      await tester.pump();

      expect(find.text('1 of 2 bought'), findsOneWidget);
      expect(find.text('1 / 2 left'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('To Buy (1)'), findsOneWidget);
      expect(find.text('Bought (1)'), findsOneWidget);

      await tester.tap(find.text('Clear Checked').first);
      await tester.pump();
      await tester.pump();

      expect(find.text('0 of 1 bought'), findsOneWidget);
      expect(find.text('Apples'), findsNothing);
      expect(find.text('Milk'), findsOneWidget);
    });
  });
}
