import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/screens/week_planner_screen.dart';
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

  group('WeekPlannerScreen', () {
    testWidgets('renders current week header and navigates next/prev/this week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => WeekPlannerScreen(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('Nov 23 – 29'), findsOneWidget);
      expect(find.text('0/4 planned'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Today'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Today'), findsOneWidget);

      await tester.tap(find.byTooltip('Next week'));
      await tester.pump();
      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);

      await tester.tap(find.text('This week'));
      await tester.pump();
      expect(find.text('Nov 23 – 29'), findsOneWidget);
      expect(find.text('0/4 planned'), findsAtLeastNWidgets(1));
    });

    testWidgets('adds quick meal via slot picker and removes it', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => WeekPlannerScreen(controller: controller),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Breakfast').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Quick Meal'));
      await tester.pump();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Meal name'),
        'Banana Pancakes',
      );
      await tester.tap(find.text('Add to Plan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Banana Pancakes'), findsOneWidget);
      expect(find.text('1/4 planned'), findsOneWidget);
      expect(controller.selectedWeekMeals.length, 1);

      await tester.tap(find.byTooltip('Meal actions').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Remove'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Banana Pancakes'), findsNothing);
      expect(controller.selectedWeekMeals, isEmpty);
    });
  });
}
