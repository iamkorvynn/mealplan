import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/main.dart';
import 'package:mealplan/models/models.dart';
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

  group('End-to-end MealPlan user journeys', () {
    testWidgets('navigates from Dashboard to Recipes and creates a recipe', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await tester.pumpWidget(MealPlanApp(controller: controller));

      await tester.tap(find.text('Recipes'));
      await tester.pump();
      await tester.tap(find.text('Add First Recipe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipe name'),
        'Veggie Stir Fry',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ingredient name'),
        'Broccoli',
      );
      await tester.scrollUntilVisible(
        find.text('Save Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Recipe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Veggie Stir Fry'), findsAtLeastNWidgets(1));
      expect(controller.recipes.length, 1);
    });

    testWidgets('plans recipe, inspects auto grocery list, and shops in Shopping Mode', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Tofu Bowl',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Tofu',
            quantity: 200,
            unit: 'g',
            category: GroceryCategory.meat,
          ),
          Ingredient(
            name: 'Spinach',
            quantity: 100,
            unit: 'g',
            category: GroceryCategory.produce,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );

      await tester.pumpWidget(MealPlanApp(controller: controller));
      await tester.tap(find.text('Grocery'));
      await tester.pump();

      expect(find.text('Tofu'), findsOneWidget);
      expect(find.text('Spinach'), findsOneWidget);

      await tester.tap(find.text('Shop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('To Buy (2)'), findsOneWidget);
      await tester.tap(find.text('Tofu').last);
      await tester.pump();
      expect(find.text('1 of 2 bought'), findsOneWidget);
    });

    testWidgets('opens meal breakdown sheet from Grocery tab', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Egg Fried Rice',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Rice',
            quantity: 2,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );

      await tester.pumpWidget(MealPlanApp(controller: controller));
      await tester.tap(find.text('Grocery'));
      await tester.pump();

      await tester.tap(find.text('1 meal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Meal breakdown'), findsOneWidget);
      expect(find.text('Egg Fried Rice'), findsOneWidget);
    });

    testWidgets('verifies Stats tab updates after planning meals', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      final Recipe rec = await controller.addRecipe(
        name: 'Oats',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Oats', quantity: 1, unit: 'cup'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.breakfast,
        recipeId: rec.id,
      );

      await tester.pumpWidget(MealPlanApp(controller: controller));
      await tester.tap(find.text('Stats'));
      await tester.pump();

      expect(find.text('1/28'), findsOneWidget);
      expect(find.text('Oats'), findsOneWidget);
    });

    testWidgets('switches theme mode to dark via Settings inside MealPlanApp', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await tester.pumpWidget(MealPlanApp(controller: controller));

      await tester.tap(find.byTooltip('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Dark'));
      await tester.pump();

      expect(controller.settings.themeMode, AppThemeMode.dark);
    });

    testWidgets('clearAllData resets Dashboard back to empty zero state', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        customTitle: 'Temp Dinner',
      );

      await tester.pumpWidget(MealPlanApp(controller: controller));
      expect(find.text('1/28 slots'), findsOneWidget);

      await controller.clearAllData();
      await tester.pump();
      expect(find.text('0/28 slots'), findsOneWidget);
    });
  });
}
