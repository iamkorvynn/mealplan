import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 8, 0);

  group('Recipe helpers', () {
    test('hasPrepTime and formattedPrepTime handle null, zero, and positive values', () {
      final Recipe unset = Recipe(
        id: 'r1',
        name: 'Toast',
        mealType: MealType.breakfast,
        createdAt: now,
        updatedAt: now,
      );
      expect(unset.hasPrepTime, isFalse);
      expect(unset.formattedPrepTime, '');

      final Recipe zero = unset.copyWith(prepTimeMinutes: 0);
      expect(zero.hasPrepTime, isFalse);

      final Recipe timed = unset.copyWith(prepTimeMinutes: 15);
      expect(timed.hasPrepTime, isTrue);
      expect(timed.formattedPrepTime, '15 min');
    });

    test('hasNotes and ingredientCount reflect recipe contents accurately', () {
      final Recipe emptyNotes = Recipe(
        id: 'r1',
        name: 'Salad',
        mealType: MealType.lunch,
        notes: '   ',
        ingredients: const <Ingredient>[
          Ingredient(name: 'Lettuce', quantity: 1, unit: 'head'),
          Ingredient(name: 'Tomato', quantity: 2, unit: 'pcs'),
        ],
        createdAt: now,
        updatedAt: now,
      );
      expect(emptyNotes.hasNotes, isFalse);
      expect(emptyNotes.ingredientCount, 2);

      final Recipe withNotes = emptyNotes.copyWith(notes: 'Toss cold');
      expect(withNotes.hasNotes, isTrue);
    });
  });
}
