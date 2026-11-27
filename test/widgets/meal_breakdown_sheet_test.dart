import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/meal_breakdown_sheet.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('showMealBreakdownSheet', () {
    testWidgets('displays per-meal contributions in bottom sheet', (
      WidgetTester tester,
    ) async {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Garlic',
        normalizedName: 'garlic',
        quantity: 5,
        unit: 'clove',
        normalizedUnit: 'clove',
        category: GroceryCategory.produce,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Pasta',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            quantity: 3,
            unit: 'clove',
          ),
          GroceryContribution(
            plannedMealId: 'm2',
            mealTitle: 'Stir Fry',
            dateKey: '2026-11-25',
            mealType: MealType.lunch,
            quantity: 2,
            unit: 'clove',
          ),
        ],
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showMealBreakdownSheet(context, item),
                    child: const Text('Show Breakdown'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show Breakdown'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Garlic'), findsOneWidget);
      expect(find.text('Total needed: 5 clove'), findsOneWidget);
      expect(find.text('Pasta'), findsOneWidget);
      expect(find.text('Stir Fry'), findsOneWidget);
      expect(find.text('3 clove'), findsOneWidget);
      expect(find.text('2 clove'), findsOneWidget);
    });
  });
}
