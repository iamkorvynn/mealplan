import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/stats_screen.dart';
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

  group('StatsScreen navigation and empty states', () {
    testWidgets('shows empty notice for most-cooked recipes when none planned', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );
      expect(
        find.text('Plan saved recipes to see your most-cooked favorites here.'),
        findsOneWidget,
      );
      expect(find.text('0/28'), findsOneWidget);
    });

    testWidgets('switches stats when navigating to previous week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addPlannedMeal(
        dateKey: '2026-11-18',
        mealType: MealType.dinner,
        customTitle: 'Prev Dinner',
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

      expect(find.text('0/28'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous week'));
      await tester.pump();

      expect(find.text('Nov 16 – 22'), findsOneWidget);
      expect(find.text('1/28'), findsOneWidget);
    });

    testWidgets('shows negative delta pill when current week drops below prior week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.lunch,
        customTitle: 'A',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-17',
        mealType: MealType.dinner,
        customTitle: 'B',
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

      expect(find.text('-2 vs last wk'), findsOneWidget);
    });

    testWidgets('displays distinct ingredients count for current week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Tacos',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Tortilla', quantity: 4, unit: 'pcs'),
          Ingredient(name: 'Beans', quantity: 1, unit: 'can'),
          Ingredient(name: 'Salsa', quantity: 0.5, unit: 'cup'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );

      expect(find.text('Distinct ingredients'), findsOneWidget);
      expect(find.text('3'), findsAtLeastNWidgets(1));
    });

    testWidgets('jumps back to current week from This week button', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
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

      await tester.tap(find.byTooltip('Next week'));
      await tester.pump();
      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);

      await tester.tap(find.text('This week'));
      await tester.pump();
      expect(find.text('Nov 23 – 29'), findsOneWidget);
    });

    testWidgets('displays rank count circle for top cooked recipe', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Favorite Soup',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );

      expect(find.text('Favorite Soup'), findsOneWidget);
      expect(find.text('2'), findsAtLeastNWidgets(1));
    });
  });
}
