import 'package:material_ui/material_ui.dart';

/// Daily meal slot categories in chronological order.
enum MealType {
  breakfast(
    key: 'breakfast',
    label: 'Breakfast',
    shortLabel: 'Brk',
    icon: Icons.wb_sunny_outlined,
    sortOrder: 0,
  ),
  lunch(
    key: 'lunch',
    label: 'Lunch',
    shortLabel: 'Lun',
    icon: Icons.lunch_dining_outlined,
    sortOrder: 1,
  ),
  dinner(
    key: 'dinner',
    label: 'Dinner',
    shortLabel: 'Din',
    icon: Icons.dinner_dining_outlined,
    sortOrder: 2,
  ),
  snack(
    key: 'snack',
    label: 'Snack',
    shortLabel: 'Snk',
    icon: Icons.bakery_dining_outlined,
    sortOrder: 3,
  );

  const MealType({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.sortOrder,
  });

  final String key;
  final String label;
  final String shortLabel;
  final IconData icon;
  final int sortOrder;

  /// Parses a persisted string key into a [MealType], defaulting to [MealType.dinner].
  static MealType fromKey(String key) {
    final String normalized = key.trim().toLowerCase();
    for (final MealType type in MealType.values) {
      if (type.key == normalized) {
        return type;
      }
    }
    return MealType.dinner;
  }
}
