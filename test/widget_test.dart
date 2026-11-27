import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/main.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  testWidgets('MealPlanApp starts empty with no demo data', (
    WidgetTester tester,
  ) async {
    final MealPlanController controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();

    await tester.pumpWidget(MealPlanApp(controller: controller));
    await tester.pump();

    expect(find.text('Your Kitchen Hub'), findsOneWidget);
    expect(find.text('0/28 slots'), findsOneWidget);
    expect(find.text('0 saved recipes'), findsOneWidget);
    expect(find.text('No items yet'), findsOneWidget);
  });
}
