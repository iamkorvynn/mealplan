import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/grocery_item_tile.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryItemTile', () {
    testWidgets('displays item quantity, tags, and handles actions', (
      WidgetTester tester,
    ) async {
      bool toggled = false;
      bool edited = false;
      bool deleted = false;
      bool breakdownOpened = false;

      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Tomato',
        normalizedName: 'tomato',
        quantity: 4,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.produce,
        isEdited: true,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Salad',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            quantity: 2,
            unit: 'pcs',
          ),
          GroceryContribution(
            plannedMealId: 'm2',
            mealTitle: 'Salsa',
            dateKey: '2026-11-25',
            mealType: MealType.dinner,
            quantity: 2,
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
              onToggleChecked: () => toggled = true,
              onEdit: () => edited = true,
              onDelete: () => deleted = true,
              onShowBreakdown: () => breakdownOpened = true,
            ),
          ),
        ),
      );

      expect(find.text('Tomato'), findsOneWidget);
      expect(find.text('4 pcs'), findsOneWidget);
      expect(find.text('Edited'), findsOneWidget);
      expect(find.text('2 meals'), findsOneWidget);

      await tester.tap(find.text('2 meals'));
      await tester.pump();
      expect(breakdownOpened, isTrue);

      await tester.tap(find.byTooltip('Edit item'));
      await tester.pump();
      expect(edited, isTrue);

      await tester.tap(find.byTooltip('Remove item'));
      await tester.pump();
      expect(deleted, isTrue);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(toggled, isTrue);
    });

    testWidgets('largeTarget hides edit and delete buttons for shopping mode', (
      WidgetTester tester,
    ) async {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 1,
        unit: 'L',
        normalizedUnit: 'l',
        category: GroceryCategory.dairy,
        isManual: true,
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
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

      expect(find.text('Manual'), findsOneWidget);
      expect(find.byTooltip('Edit item'), findsNothing);
      expect(find.byTooltip('Remove item'), findsNothing);
    });
  });
}
