import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/meal_breakdown_sheet.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('showMealBreakdownSheet edge cases', () {
    testWidgets('displays manual item notice when contributions list is empty', (
      WidgetTester tester,
    ) async {
      final GroceryItem manual = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Olive Oil',
        normalizedName: 'olive oil',
        quantity: 1,
        unit: 'bottle',
        normalizedUnit: 'bottle',
        category: GroceryCategory.pantry,
        isManual: true,
        createdAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showMealBreakdownSheet(context, manual),
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Manually added grocery item.'), findsOneWidget);
      expect(find.text('Pantry'), findsOneWidget);
    });
  });
}
