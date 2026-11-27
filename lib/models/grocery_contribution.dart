import 'meal_type.dart';

/// Tracks how a specific planned meal contributes to a grocery item.
class GroceryContribution {
  const GroceryContribution({
    required this.plannedMealId,
    required this.mealTitle,
    required this.dateKey,
    required this.mealType,
    required this.quantity,
    required this.unit,
  });

  final String plannedMealId;
  final String mealTitle;
  final String dateKey;
  final MealType mealType;
  final double quantity;
  final String unit;

  /// Serializes this contribution to a JSON-compatible map.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'plannedMealId': plannedMealId,
      'mealTitle': mealTitle,
      'dateKey': dateKey,
      'mealType': mealType.key,
      'quantity': quantity,
      'unit': unit,
    };
  }

  /// Deserializes a [GroceryContribution] from a JSON map.
  factory GroceryContribution.fromJson(Map<String, Object?> json) {
    return GroceryContribution(
      plannedMealId: (json['plannedMealId'] as String?) ?? '',
      mealTitle: (json['mealTitle'] as String?) ?? '',
      dateKey: (json['dateKey'] as String?) ?? '',
      mealType: MealType.fromKey((json['mealType'] as String?) ?? 'dinner'),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: (json['unit'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GroceryContribution &&
        other.plannedMealId == plannedMealId &&
        other.mealTitle == mealTitle &&
        other.dateKey == dateKey &&
        other.mealType == mealType &&
        other.quantity == quantity &&
        other.unit == unit;
  }

  @override
  int get hashCode => Object.hash(
        plannedMealId,
        mealTitle,
        dateKey,
        mealType,
        quantity,
        unit,
      );
}
