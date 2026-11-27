import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/meal_type.dart';
import 'package:mealplan/widgets/meal_type_badge.dart';

void main() {
  group('MealTypeBadge', () {
    testWidgets('renders full and compact labels for all meal types', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                for (final MealType type in MealType.values)
                  MealTypeBadge(mealType: type),
                const MealTypeBadge(mealType: MealType.breakfast, compact: true),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Breakfast'), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Dinner'), findsOneWidget);
      expect(find.text('Snack'), findsOneWidget);
      expect(find.text('Brk'), findsOneWidget);
    });
  });
}
