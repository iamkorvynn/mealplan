import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipe_detail_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('RecipeDetailScreen scaling preview', () {
    testWidgets('scales displayed ingredient quantities without altering saved recipe', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final Recipe recipe = await controller.addRecipe(
        name: 'Pancakes',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Flour',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeDetailScreen(
            controller: controller,
            recipeId: recipe.id,
          ),
        ),
      );

      expect(find.text('1 cup'), findsOneWidget);

      await tester.tap(find.byTooltip('More servings'));
      await tester.pump();
      await tester.tap(find.byTooltip('More servings'));
      await tester.pump();

      expect(find.text('Scaled preview (4 serv)'), findsOneWidget);
      expect(find.text('2 cup'), findsOneWidget);
      expect(controller.recipesById[recipe.id]?.servings, 2);
    });
  });
}
