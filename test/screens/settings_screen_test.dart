import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/settings_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('SettingsScreen', () {
    testWidgets('updates default servings, theme mode, and clears all data', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addRecipe(
        name: 'Toast',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byTooltip('Increase default servings'));
      await tester.pump();
      expect(controller.settings.defaultServings, 3);

      await tester.tap(find.text('Dark'));
      await tester.pump();
      expect(controller.settings.themeMode, AppThemeMode.dark);

      await tester.scrollUntilVisible(
        find.text('MealPlan • v1.1.0'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('MealPlan • v1.1.0'), findsOneWidget);

      await tester.tap(find.text('Clear All Data'));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump();

      expect(controller.recipes, isEmpty);
      expect(controller.settings, const AppSettings.defaults());
    });
  });
}
