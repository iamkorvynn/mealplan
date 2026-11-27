import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/screens.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';
import 'package:mealplan/theme/app_theme.dart';

void main() {
  Future<MealPlanController> createPopulatedController() async {
    final MealPlanController controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
    final Recipe rec = await controller.addRecipe(
      name: 'Dark Mode Chili',
      mealType: MealType.dinner,
      servings: 2,
      ingredients: const <Ingredient>[
        Ingredient(
          name: 'Beans',
          quantity: 1,
          unit: 'can',
          category: GroceryCategory.pantry,
        ),
      ],
    );
    await controller.addPlannedMeal(
      dateKey: '2026-11-27',
      mealType: MealType.dinner,
      recipeId: rec.id,
    );
    return controller;
  }

  Widget wrapDark(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.dark,
      home: child,
    );
  }

  group('Dark theme rendering across all screens', () {
    testWidgets('DashboardScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(
        wrapDark(Scaffold(body: DashboardScreen(controller: c, onNavigateTab: (_) {}))),
      );
      expect(find.text('Your Kitchen Hub'), findsOneWidget);
    });

    testWidgets('WeekPlannerScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(Scaffold(body: WeekPlannerScreen(controller: c))));
      expect(find.text('Copy Last Week'), findsOneWidget);
    });

    testWidgets('RecipesScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(RecipesScreen(controller: c)));
      expect(find.text('Dark Mode Chili'), findsOneWidget);
    });

    testWidgets('RecipeDetailScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(
        wrapDark(RecipeDetailScreen(controller: c, recipeId: c.recipes.single.id)),
      );
      expect(find.text('Dark Mode Chili'), findsOneWidget);
    });

    testWidgets('GroceryListScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(GroceryListScreen(controller: c)));
      expect(find.text('Beans'), findsOneWidget);
    });

    testWidgets('ShoppingModeScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(ShoppingModeScreen(controller: c)));
      expect(find.text('0 of 1 bought'), findsOneWidget);
    });

    testWidgets('StatsScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(Scaffold(body: StatsScreen(controller: c))));
      expect(find.text('Weekly Overview'), findsOneWidget);
    });

    testWidgets('SettingsScreen renders cleanly in dark theme', (
      WidgetTester tester,
    ) async {
      final MealPlanController c = await createPopulatedController();
      await tester.pumpWidget(wrapDark(SettingsScreen(controller: c)));
      expect(find.text('Planning Preferences'), findsOneWidget);
    });
  });
}
