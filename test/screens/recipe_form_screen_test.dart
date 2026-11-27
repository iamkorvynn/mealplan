import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipe_form_screen.dart';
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

  group('RecipeFormScreen', () {
    testWidgets('creates a new recipe with auto-guessed ingredient category', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeFormScreen(controller: controller),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipe name'),
        'Tomato Omelette',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ingredient name'),
        'Tomato',
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Save Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Recipe'));
      await tester.pump();
      await tester.pump();

      expect(controller.recipes.length, 1);
      final Recipe saved = controller.recipes.single;
      expect(saved.name, 'Tomato Omelette');
      expect(saved.ingredients.single.name, 'Tomato');
      expect(saved.ingredients.single.category, GroceryCategory.produce);
    });

    testWidgets('validates off-screen ingredient fields on save (SingleChildScrollView)', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeFormScreen(controller: controller),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipe name'),
        'Big Stew',
      );
      // Fill first ingredient so only later off-screen ingredient is blank
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ingredient name').first,
        'Beef',
      );

      // Add 5 more ingredient rows so top fields and later fields span beyond viewport
      for (int i = 0; i < 5; i++) {
        await tester.scrollUntilVisible(
          find.text('Add Ingredient'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Add Ingredient'));
        await tester.pump();
      }

      await tester.scrollUntilVisible(
        find.text('Save Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Recipe'));
      await tester.pump();

      expect(controller.recipes, isEmpty);
      expect(find.text('Ingredient name is required'), findsAtLeastNWidgets(1));
    });
  });
}
