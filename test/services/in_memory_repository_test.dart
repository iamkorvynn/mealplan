import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';

void main() {
  late InMemoryMealPlanRepository repo;
  final DateTime now = DateTime(2026, 11, 27, 8, 0);

  setUp(() async {
    repo = InMemoryMealPlanRepository();
    await repo.initialize();
  });

  group('InMemoryMealPlanRepository', () {
    test('starts empty across all collections', () async {
      expect(await repo.getAllRecipes(), isEmpty);
      expect(await repo.getAllPlannedMeals(), isEmpty);
      expect(await repo.getGroceryItemsForWeek('2026-11-23'), isEmpty);
      expect(await repo.getSettings(), const AppSettings.defaults());
    });

    test('deleteRecipe converts dependent planned meals to customTitle', () async {
      await repo.saveRecipe(Recipe(
        id: 'r1',
        name: 'Curry',
        mealType: MealType.dinner,
        createdAt: now,
        updatedAt: now,
      ));
      await repo.savePlannedMeal(PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'r1',
        createdAt: now,
      ));

      await repo.deleteRecipe('r1');
      final PlannedMeal remaining = (await repo.getAllPlannedMeals()).single;
      expect(remaining.recipeId, isNull);
      expect(remaining.customTitle, 'Curry');
    });

    test('replaceGroceryItemsForWeek isolates weeks and clearAllData resets', () async {
      final GroceryItem g1 = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Eggs',
        normalizedName: 'eggs',
        quantity: 6,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      await repo.replaceGroceryItemsForWeek('2026-11-23', <GroceryItem>[g1]);
      expect((await repo.getGroceryItemsForWeek('2026-11-23')).length, 1);

      await repo.saveSettings(const AppSettings(defaultServings: 6));
      await repo.clearAllData();

      expect(await repo.getGroceryItemsForWeek('2026-11-23'), isEmpty);
      expect(await repo.getSettings(), const AppSettings.defaults());
    });
  });
}
