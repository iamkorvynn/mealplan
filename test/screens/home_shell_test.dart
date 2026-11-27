import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/screens/home_shell.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('HomeShell', () {
    testWidgets('switches across all 5 navigation tabs and opens Settings', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          home: HomeShell(controller: controller),
        ),
      );

      expect(find.text('Your Kitchen Hub'), findsOneWidget);

      await tester.tap(find.text('Planner'));
      await tester.pump();
      expect(find.text('Week Planner'), findsOneWidget);

      await tester.tap(find.text('Recipes'));
      await tester.pump();
      expect(find.text('Your recipe library is empty'), findsOneWidget);

      await tester.tap(find.text('Grocery'));
      await tester.pump();
      expect(find.text('Grocery list is empty'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Plan Stats'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Planning Preferences'), findsOneWidget);
    });
  });
}
