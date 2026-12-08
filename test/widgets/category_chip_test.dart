import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/theme/app_theme.dart';
import 'package:mealplan/widgets/category_chip.dart';

void main() {
  group('CategoryChip', () {
    testWidgets('renders label, icon, and food-category color dot for every GroceryCategory', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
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

        final Color expectedDot = AppTheme.categoryDotColor(
          category,
          Brightness.light,
        );
        final Finder dotFinder = find.byWidgetPredicate((Widget widget) {
          if (widget is! Container) return false;
          final BoxDecoration? dec = widget.decoration as BoxDecoration?;
          return dec?.shape == BoxShape.circle && dec?.color == expectedDot;
        });
        expect(dotFinder, findsOneWidget);
      }
    });
  });
}
