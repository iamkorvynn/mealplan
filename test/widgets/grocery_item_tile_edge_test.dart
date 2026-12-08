import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/theme/app_theme.dart';
import 'package:mealplan/widgets/grocery_item_tile.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryItemTile edge cases', () {
    testWidgets('applies lineThrough decoration and citrus checkbox when item is checked', (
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
          theme: AppTheme.lightTheme(),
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

      final Checkbox checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.activeColor, AppTheme.citrusOrange);
    });

    testWidgets('largeTarget enforces >= 70dp touch row height for shopping mode', (
      WidgetTester tester,
    ) async {
      final GroceryItem item = GroceryItem(
        id: 'g2',
        weekStartKey: '2026-11-23',
        name: 'Spinach',
        normalizedName: 'spinach',
        quantity: 250,
        unit: 'g',
        normalizedUnit: 'g',
        category: GroceryCategory.produce,
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: GroceryItemTile(
              item: item,
              largeTarget: true,
              onToggleChecked: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      final Size rowSize = tester.getSize(find.byType(Card));
      expect(rowSize.height, greaterThanOrEqualTo(70));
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
