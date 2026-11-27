import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/grocery_item_tile.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryItemTile edge cases', () {
    testWidgets('applies lineThrough decoration when item is checked', (
      WidgetTester tester,
    ) async {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Oats',
        normalizedName: 'oats',
        quantity: 2,
        unit: 'cup',
        normalizedUnit: 'cup',
        category: GroceryCategory.pantry,
        isChecked: true,
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GroceryItemTile(
              item: item,
              onToggleChecked: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      final Text title = tester.widget<Text>(find.text('Oats'));
      expect(title.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('shows singular 1 meal pill when single contribution exists', (
      WidgetTester tester,
    ) async {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Lemon',
        normalizedName: 'lemon',
        quantity: 1,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.produce,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Tea',
            dateKey: '2026-11-27',
            mealType: MealType.snack,
            quantity: 1,
            unit: 'pcs',
          ),
        ],
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GroceryItemTile(
              item: item,
              onToggleChecked: () {},
              onEdit: () {},
              onDelete: () {},
              onShowBreakdown: () {},
            ),
          ),
        ),
      );

      expect(find.text('1 meal'), findsOneWidget);
    });
  });
}
