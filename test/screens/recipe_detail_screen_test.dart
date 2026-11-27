import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipe_detail_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('RecipeDetailScreen', () {
    testWidgets('displays ingredients, notes, toggles favorite, and deletes recipe', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final Recipe recipe = await controller.addRecipe(
        name: 'Pesto Pasta',
        mealType: MealType.dinner,
        prepTimeMinutes: 15,
        servings: 3,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Penne',
            quantity: 300,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ],
        notes: 'Reserve pasta water',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeDetailScreen(
            controller: controller,
            recipeId: recipe.id,
          ),
        ),
      );

      expect(find.text('Pesto Pasta'), findsOneWidget);
      expect(find.text('3 servings'), findsOneWidget);
      expect(find.text('15 min prep'), findsOneWidget);
      expect(find.text('Penne'), findsOneWidget);
      expect(find.text('300 g'), findsOneWidget);
      expect(find.text('Reserve pasta water'), findsOneWidget);

      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      expect(controller.recipesById[recipe.id]?.isFavorite, isTrue);

      await tester.tap(find.byTooltip('Delete recipe'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump();

      expect(controller.recipes, isEmpty);
    });
  });
}
