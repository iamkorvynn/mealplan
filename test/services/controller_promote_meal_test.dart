import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('MealPlanController.saveCustomMealAsRecipe', () {
    test('promotes a custom planned meal to a saved recipe and links the slot', () async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      final PlannedMeal custom = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        customTitle: 'Garlic Rice',
        notes: 'Use leftover rice',
        servings: 3,
      );

      final Recipe? promoted = await controller.saveCustomMealAsRecipe(custom);
      expect(promoted, isNotNull);
      expect(promoted!.name, 'Garlic Rice');
      expect(promoted.mealType, MealType.dinner);
      expect(promoted.servings, 3);
      expect(promoted.notes, 'Use leftover rice');

      final PlannedMeal? linked = controller.mealForSlot(
        '2026-11-27',
        MealType.dinner,
      );
      expect(linked?.isCustom, isFalse);
      expect(linked?.recipeId, promoted.id);
    });
  });
}
