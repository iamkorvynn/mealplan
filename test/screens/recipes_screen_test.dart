import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/recipes_screen.dart';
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

  group('RecipesScreen', () {
    testWidgets('shows empty state when library has no recipes', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: RecipesScreen(controller: controller),
        ),
      );

      expect(find.text('Your recipe library is empty'), findsOneWidget);
      expect(find.text('Add First Recipe'), findsOneWidget);
    });

    testWidgets('filters recipes by search query, meal type, and favorites', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();
      await controller.addRecipe(
        name: 'Oatmeal',
        mealType: MealType.breakfast,
        servings: 1,
        isFavorite: true,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Oats', quantity: 1, unit: 'cup'),
        ],
      );
      await controller.addRecipe(
        name: 'Tacos',
        mealType: MealType.dinner,
        servings: 2,
        isFavorite: false,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Tortilla', quantity: 4, unit: 'pcs'),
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

      expect(find.text('Recipe Library'), findsOneWidget);
      expect(find.text('2 saved'), findsOneWidget);
      expect(find.text('Oatmeal'), findsOneWidget);
      expect(find.text('Tacos'), findsOneWidget);

      await tester.tap(find.text('Favorites'));
      await tester.pump();
      expect(find.text('Oatmeal'), findsOneWidget);
      expect(find.text('Tacos'), findsNothing);

      await tester.tap(find.text('Favorites'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'tortilla');
      await tester.pump();
      expect(find.text('Oatmeal'), findsNothing);
      expect(find.text('Tacos'), findsOneWidget);
    });
  });
}
