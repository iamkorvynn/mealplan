import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/day_meal_slot_tile.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('DayMealSlotTile', () {
    testWidgets('empty slot invokes onAdd when tapped', (
      WidgetTester tester,
    ) async {
      bool added = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DayMealSlotTile(
              mealType: MealType.breakfast,
              meal: null,
              recipesById: const <String, Recipe>{},
              onAdd: () => added = true,
              onEdit: () {},
              onMove: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Breakfast'), findsOneWidget);
      await tester.tap(find.text('Breakfast'));
      await tester.pump();
      expect(added, isTrue);
    });

    testWidgets('filled slot displays meal info and menu triggers edit/move/delete', (
      WidgetTester tester,
    ) async {
      bool edited = false;
      bool moved = false;
      bool deleted = false;

      final PlannedMeal meal = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Veggie Wrap',
        notes: 'Extra hummus',
        servings: 2,
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DayMealSlotTile(
              mealType: MealType.lunch,
              meal: meal,
              recipesById: const <String, Recipe>{},
              onAdd: () {},
              onEdit: () => edited = true,
              onMove: () => moved = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('Veggie Wrap'), findsOneWidget);
      expect(find.text('Extra hummus'), findsOneWidget);
      expect(find.text('· Quick'), findsOneWidget);

      await tester.tap(find.text('Veggie Wrap'));
      await tester.pump();
      expect(edited, isTrue);

      await tester.tap(find.byTooltip('Meal actions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Move to slot'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(moved, isTrue);

      await tester.tap(find.byTooltip('Meal actions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Remove'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(deleted, isTrue);
    });
  });
}
