import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/screens/dashboard_screen.dart';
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

  group('DashboardScreen quick actions and navigation', () {
    testWidgets('opens ShoppingModeScreen when tapping Shopping Mode', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onNavigateTab: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Shopping Mode'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Shopping Mode'), findsAtLeastNWidgets(1));
      expect(find.text('0 of 0 bought'), findsOneWidget);
    });

    testWidgets('opens RecipeFormScreen when tapping New Recipe', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onNavigateTab: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('New Recipe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('New Recipe'), findsAtLeastNWidgets(1));
      expect(find.text('Save Recipe'), findsOneWidget);
    });

    testWidgets('tapping empty today slot opens SlotPickerSheet', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onNavigateTab: (_) {},
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Plan breakfast'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Plan breakfast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Add Breakfast'), findsOneWidget);
    });
  });
}
