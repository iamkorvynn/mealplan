import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipe_detail_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('RecipeDetailScreen actions', () {
    testWidgets('shows not found when recipeId does not exist', (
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
          home: RecipeDetailScreen(
            controller: controller,
            recipeId: 'missing',
          ),
        ),
      );

      expect(find.text('Recipe not found.'), findsOneWidget);
    });

    testWidgets('schedules recipe into selected week plan via dialog', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final Recipe rec = await controller.addRecipe(
        name: 'Tofu Stir Fry',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Tofu', quantity: 200, unit: 'g'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeDetailScreen(
            controller: controller,
            recipeId: rec.id,
          ),
        ),
      );

      await tester.tap(find.text('Plan This Recipe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Schedule "Tofu Stir Fry"'), findsOneWidget);
      await tester.tap(find.text('Add to Plan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.selectedWeekMeals.length, 1);
      expect(controller.selectedWeekMeals.single.recipeId, rec.id);
    });
  });
}
