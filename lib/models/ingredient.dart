import 'grocery_category.dart';

/// An ingredient entry belonging to a recipe.
class Ingredient {
  const Ingredient({
    this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.category = GroceryCategory.other,
  });

  final String? id;
  final String name;
  final double quantity;
  final String unit;
  final GroceryCategory category;

  /// Returns a copy of this ingredient with its quantity scaled by [factor].
  Ingredient scaled(double factor) {
    return copyWith(quantity: quantity * factor);
  }

  /// Creates a copy with selectively updated fields.
  Ingredient copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    GroceryCategory? category,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
    );
  }

  /// Serializes this ingredient into a database/JSON map.
  Map<String, Object?> toMap({String? recipeId, int? sortOrder}) {
    return <String, Object?>{
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category.key,
      if (sortOrder != null) 'sort_order': sortOrder,
    };
  }

  /// Deserializes an [Ingredient] from a map.
  factory Ingredient.fromMap(Map<String, Object?> map) {
    return Ingredient(
      id: map['id'] as String?,
      name: (map['name'] as String?) ?? '',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: (map['unit'] as String?) ?? '',
      category: GroceryCategory.fromKey((map['category'] as String?) ?? 'other'),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ingredient &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.category == category;
  }

  @override
  int get hashCode => Object.hash(id, name, quantity, unit, category);
}
