import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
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

  group('WeekPlannerScreen swipe and edit', () {
    testWidgets('edits a quick meal title and notes from slot tap', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Plain Toast',
      );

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

      await tester.tap(find.text('Plain Toast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Meal name'),
        'French Toast',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes (optional)'),
        'With berries',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('French Toast'), findsOneWidget);
      expect(find.text('With berries'), findsOneWidget);
    });

    testWidgets('editing recipe meal servings updates grocery quantities', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Pasta',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Pasta', quantity: 200, unit: 'g'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.dinner,
        recipeId: rec.id,
        servings: 2,
      );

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

      await tester.tap(find.text('Pasta'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Servings'),
        '4',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.groceryItems.single.quantity, 400);
    });

    testWidgets('swiping left advances to next week', (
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
      await tester.fling(find.byType(ListView), const Offset(-300, 0), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
    });

    testWidgets('swiping right returns to previous week', (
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

      await tester.fling(find.byType(ListView), const Offset(300, 0), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Nov 16 – 22'), findsOneWidget);
    });

    testWidgets('Previous week tooltip shifts backward by 7 days', (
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

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pump();
      expect(find.text('Nov 16 – 22'), findsOneWidget);
    });

    testWidgets('Move action from slot menu opens MoveMealSheet', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.lunch,
        customTitle: 'Move Me',
      );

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

      await tester.tap(find.byTooltip('Meal actions').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Move to slot'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Move "Move Me"'), findsOneWidget);
    });
  });
}
