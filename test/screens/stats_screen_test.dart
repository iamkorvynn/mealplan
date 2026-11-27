import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/stats_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('StatsScreen', () {
    testWidgets('displays weekly overview, trend chart, and most-cooked recipes', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      final Recipe chili = await controller.addRecipe(
        name: 'Veggie Chili',
        mealType: MealType.dinner,
        servings: 4,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Beans', quantity: 2, unit: 'can'),
          Ingredient(name: 'Tomato', quantity: 3, unit: 'pcs'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.dinner,
        recipeId: chili.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-26',
        mealType: MealType.dinner,
        recipeId: chili.id,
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

      expect(find.text('Weekly Overview'), findsOneWidget);
      expect(find.text('2/28'), findsOneWidget);
      expect(find.text('Week-over-Week Meals'), findsOneWidget);
      expect(find.text('Most-Cooked Recipes'), findsOneWidget);
      expect(find.text('Veggie Chili'), findsOneWidget);
    });
  });
}
