import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  late MealPlanController controller;

  setUp(() async {
    controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
  });

  group('MealPlanController Week Plan', () {
    test('initializes empty on current week', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.recipes, isEmpty);
      expect(controller.plannedMeals, isEmpty);
      expect(controller.groceryItems, isEmpty);
      expect(controller.selectedWeekStartKey, '2026-11-23');
      expect(controller.isViewingThisWeek, isTrue);
    });

    test('navigates previous, next, and back to this week', () async {
      await controller.goToNextWeek();
      expect(controller.selectedWeekStartKey, '2026-11-30');
      expect(controller.isViewingThisWeek, isFalse);

      await controller.goToPreviousWeek();
      expect(controller.selectedWeekStartKey, '2026-11-23');
      expect(controller.isViewingThisWeek, isTrue);

      await controller.goToPreviousWeek();
      expect(controller.selectedWeekStartKey, '2026-11-16');
      await controller.goToThisWeek();
      expect(controller.selectedWeekStartKey, '2026-11-23');
    });

    test('adds, updates, moves, swaps, and deletes planned meals', () async {
      final PlannedMeal breakfast = await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Porridge',
        notes: 'With cinnamon',
        servings: 2,
      );
      final PlannedMeal dinner = await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.dinner,
        customTitle: 'Soup',
        servings: 3,
      );

      expect(controller.selectedWeekFilledSlotsCount, 2);

      await controller.updatePlannedMeal(
        breakfast.copyWith(customTitle: 'Hot Oats', servings: 4),
      );
      expect(
        controller.mealForSlot('2026-11-23', MealType.breakfast)?.customTitle,
        'Hot Oats',
      );

      // Move breakfast onto dinner slot -> swaps them!
      final PlannedMeal updatedBreakfast =
          controller.mealForSlot('2026-11-23', MealType.breakfast)!;
      await controller.movePlannedMeal(
        meal: updatedBreakfast,
        targetDateKey: '2026-11-24',
        targetMealType: MealType.dinner,
      );

      expect(
        controller.mealForSlot('2026-11-24', MealType.dinner)?.customTitle,
        'Hot Oats',
      );
      expect(
        controller.mealForSlot('2026-11-23', MealType.breakfast)?.id,
        dinner.id,
      );

      await controller.deletePlannedMeal(dinner);
      expect(controller.mealForSlot('2026-11-23', MealType.breakfast), isNull);
    });
  });
}
