import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  late NoOpReminderScheduler scheduler;
  late MealPlanController controller;

  setUp(() async {
    scheduler = NoOpReminderScheduler();
    controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: scheduler,
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
  });

  group('MealPlanController Settings, Stats, and Reset', () {
    test('updates weekStartDay and recalculates selectedWeekStart', () async {
      expect(controller.selectedWeekStartKey, '2026-11-23');
      await controller.updateSettings(
        controller.settings.copyWith(weekStartDay: DateTime.sunday),
      );
      expect(controller.selectedWeekStartKey, '2026-11-22');
    });

    test('syncs reminder scheduler when notifications are toggled', () async {
      await controller.updateSettings(
        controller.settings.copyWith(
          notificationsEnabled: true,
          reminderHour: 7,
          reminderMinute: 15,
        ),
      );
      expect(scheduler.lastEnabled, isTrue);
      expect(scheduler.lastHour, 7);
      expect(scheduler.lastMinute, 15);
    });

    test('clearAllData wipes recipes, meals, groceries, and resets settings', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Ramen',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Noodles', quantity: 200, unit: 'g'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );
      await controller.updateSettings(
        controller.settings.copyWith(defaultServings: 6),
      );

      expect(controller.currentWeekStats.mealsPlannedThisWeek, 1);
      await controller.clearAllData();

      expect(controller.recipes, isEmpty);
      expect(controller.plannedMeals, isEmpty);
      expect(controller.groceryItems, isEmpty);
      expect(controller.settings, const AppSettings.defaults());
      expect(scheduler.cancelCount, greaterThanOrEqualTo(1));
    });
  });
}
