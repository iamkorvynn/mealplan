import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/stats_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('StatsScreen week-over-week delta', () {
    testWidgets('shows positive delta pill when current week exceeds prior week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      await controller.addPlannedMeal(
        dateKey: '2026-11-17',
        mealType: MealType.lunch,
        customTitle: 'Prior Lunch',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.lunch,
        customTitle: 'M1',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.dinner,
        customTitle: 'M2',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-25',
        mealType: MealType.breakfast,
        customTitle: 'M3',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => StatsScreen(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('+2 vs last wk'), findsOneWidget);
    });
  });
}
