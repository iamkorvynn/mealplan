import 'package:material_ui/material_ui.dart';

/// Grocery aisle categories used to group shopping list items.
enum GroceryCategory {
  produce(
    key: 'produce',
    label: 'Produce',
    icon: Icons.eco_outlined,
    sortOrder: 0,
  ),
  dairy(
    key: 'dairy',
    label: 'Dairy & Eggs',
    icon: Icons.egg_outlined,
    sortOrder: 1,
  ),
  meat(
    key: 'meat',
    label: 'Meat & Seafood',
    icon: Icons.set_meal_outlined,
    sortOrder: 2,
  ),
  pantry(
    key: 'pantry',
    label: 'Pantry',
    icon: Icons.kitchen_outlined,
    sortOrder: 3,
  ),
  other(
    key: 'other',
    label: 'Other',
    icon: Icons.shopping_bag_outlined,
    sortOrder: 4,
  );

  const GroceryCategory({
    required this.key,
    required this.label,
    required this.icon,
    required this.sortOrder,
  });

  final String key;
  final String label;
  final IconData icon;
  final int sortOrder;

  /// Parses a persisted string key into a [GroceryCategory], defaulting to [GroceryCategory.other].
  static GroceryCategory fromKey(String key) {
    final String normalized = key.trim().toLowerCase();
    for (final GroceryCategory category in GroceryCategory.values) {
      if (category.key == normalized) {
        return category;
      }
    }
    return GroceryCategory.other;
  }
}
