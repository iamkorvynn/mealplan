import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipe_form_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('RecipeFormScreen edit and validation', () {
    testWidgets('pre-populates existing recipe and saves updates', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final Recipe existing = await controller.addRecipe(
        name: 'Simple Soup',
        mealType: MealType.lunch,
        prepTimeMinutes: 20,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Carrot',
            quantity: 2,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
        ],
        notes: 'Simmer gently',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeFormScreen(
            controller: controller,
            existingRecipe: existing,
          ),
        ),
      );

      expect(find.text('Edit Recipe'), findsOneWidget);
      expect(find.text('Simple Soup'), findsOneWidget);
      expect(find.text('Carrot'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipe name'),
        'Roasted Carrot Soup',
      );
      await tester.scrollUntilVisible(
        find.text('Update Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Update Recipe'));
      await tester.pump();
      await tester.pump();

      expect(controller.recipesById[existing.id]?.name, 'Roasted Carrot Soup');
    });

    testWidgets('validates empty recipe name and invalid servings', (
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
          home: RecipeFormScreen(controller: controller),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Servings'),
        '0',
      );
      await tester.scrollUntilVisible(
        find.text('Save Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Recipe'));
      await tester.pump();

      expect(find.text('Recipe name is required'), findsOneWidget);
      expect(find.text('Must be between 1 and 24'), findsOneWidget);
    });
  });
}
