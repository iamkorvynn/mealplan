import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/widgets/category_chip.dart';

void main() {
  group('CategoryChip', () {
    testWidgets('renders label and icon for every GroceryCategory', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Wrap(
              children: GroceryCategory.values
                  .map((GroceryCategory c) => CategoryChip(category: c))
                  .toList(),
            ),
          ),
        ),
      );

      for (final GroceryCategory category in GroceryCategory.values) {
        expect(find.text(category.label), findsOneWidget);
        expect(find.byIcon(category.icon), findsOneWidget);
      }
    });
  });
}
