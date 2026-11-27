import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipes_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('RecipesScreen interactions', () {
    testWidgets('opens RecipeDetailScreen and toggles favorite from card', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final Recipe rec = await controller.addRecipe(
        name: 'Shakshuka',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Eggs', quantity: 4, unit: 'pcs'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => RecipesScreen(controller: controller),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      expect(controller.recipesById[rec.id]?.isFavorite, isTrue);

      await tester.tap(find.text('Shakshuka'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Plan This Recipe'), findsOneWidget);
    });

    testWidgets('clears search input via suffix button and filters by meal type', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addRecipe(
        name: 'Oats',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[],
      );
      await controller.addRecipe(
        name: 'Burger',
        mealType: MealType.dinner,
        servings: 1,
        ingredients: const <Ingredient>[],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => RecipesScreen(controller: controller),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'oats');
      await tester.pump();
      expect(find.text('Oats'), findsOneWidget);
      expect(find.text('Burger'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.text('Burger'), findsOneWidget);

      await tester.tap(find.text('Dinner'));
      await tester.pump();
      expect(find.text('Oats'), findsNothing);
      expect(find.text('Burger'), findsOneWidget);
    });
  });
}
