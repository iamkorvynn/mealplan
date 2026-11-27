import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('MealPlanController.setAllGroceryItemsChecked', () {
    test('checks and unchecks all grocery items in current week', () async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      await controller.addManualGroceryItem(
        name: 'Apples',
        quantity: 3,
        unit: 'pcs',
      );
      await controller.addManualGroceryItem(
        name: 'Oats',
        quantity: 1,
        unit: 'bag',
      );
      expect(controller.checkedGroceryCount, 0);

      await controller.setAllGroceryItemsChecked(true);
      expect(controller.checkedGroceryCount, 2);

      await controller.setAllGroceryItemsChecked(false);
      expect(controller.checkedGroceryCount, 0);
    });
  });
}
