import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/screens/settings_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('SettingsScreen interactions', () {
    testWidgets('toggles daily reminder and displays reminder time row', (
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
          home: SettingsScreen(controller: controller),
        ),
      );

      expect(find.text('Reminder time'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Daily meal prep reminder'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Daily meal prep reminder'));
      await tester.pump();

      expect(controller.settings.notificationsEnabled, isTrue);
      expect(find.text('Reminder time'), findsOneWidget);
    });

    testWidgets('decreases default servings down to minimum 1', (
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
          home: SettingsScreen(controller: controller),
        ),
      );

      expect(controller.settings.defaultServings, 2);
      await tester.tap(find.byTooltip('Decrease default servings'));
      await tester.pump();
      expect(controller.settings.defaultServings, 1);

      // Tapping again at min does not drop below 1
      await tester.tap(find.byTooltip('Decrease default servings'));
      await tester.pump();
      expect(controller.settings.defaultServings, 1);
    });
  });
}
