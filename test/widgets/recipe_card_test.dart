import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/recipe_card.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('RecipeCard', () {
    testWidgets('displays recipe details and handles tap and favorite toggle', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      bool favToggled = false;

      final Recipe recipe = Recipe(
        id: 'r1',
        name: 'Garlic Salmon',
        mealType: MealType.dinner,
        prepTimeMinutes: 25,
        servings: 4,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Salmon', quantity: 500, unit: 'g'),
          Ingredient(name: 'Garlic', quantity: 3, unit: 'clove'),
        ],
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: recipe,
              onTap: () => tapped = true,
              onToggleFavorite: () => favToggled = true,
            ),
          ),
        ),
      );

      expect(find.text('Garlic Salmon'), findsOneWidget);
      expect(find.text('4 serv'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text('2 ing'), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsOneWidget);

      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      expect(favToggled, isTrue);

      await tester.tap(find.text('Garlic Salmon'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
