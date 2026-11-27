import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/widgets/recipe_card.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('RecipeCard edge cases', () {
    testWidgets('hides prep time pill when prepTimeMinutes is null', (
      WidgetTester tester,
    ) async {
      final Recipe recipe = Recipe(
        id: 'r1',
        name: 'Quick Toast',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[],
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: recipe,
              onTap: () {},
              onToggleFavorite: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.timer_outlined), findsNothing);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('0 ing'), findsOneWidget);
    });
  });
}
