import 'package:flutter/foundation.dart';

import 'ingredient.dart';
import 'meal_type.dart';

/// A reusable recipe saved in the user's local library.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.mealType,
    this.prepTimeMinutes,
    this.servings = 2,
    this.ingredients = const <Ingredient>[],
    this.notes = '',
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final MealType mealType;
  final int? prepTimeMinutes;
  final int servings;
  final List<Ingredient> ingredients;
  final String notes;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Whether this recipe specifies a preparation time.
  bool get hasPrepTime => prepTimeMinutes != null && prepTimeMinutes! > 0;

  /// Whether this recipe has non-empty preparation notes.
  bool get hasNotes => notes.trim().isNotEmpty;

  /// Number of ingredients in this recipe.
  int get ingredientCount => ingredients.length;

  /// Human-readable prep time label or empty string if unset.
  String get formattedPrepTime =>
      prepTimeMinutes == null ? '' : '$prepTimeMinutes min';

  /// Scales all ingredients proportionally for [targetServings].
  List<Ingredient> scaledIngredients(int targetServings) {
    if (servings <= 0 || targetServings <= 0 || targetServings == servings) {
      return ingredients;
    }
    final double factor = targetServings / servings;
    return ingredients.map((Ingredient i) => i.scaled(factor)).toList();
  }

  /// Creates a copy with selectively updated fields.
  Recipe copyWith({
    String? id,
    String? name,
    MealType? mealType,
    int? prepTimeMinutes,
    bool clearPrepTime = false,
    int? servings,
    List<Ingredient>? ingredients,
    String? notes,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      mealType: mealType ?? this.mealType,
      prepTimeMinutes:
          clearPrepTime ? null : (prepTimeMinutes ?? this.prepTimeMinutes),
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes core recipe columns into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'meal_type': mealType.key,
      'prep_time_minutes': prepTimeMinutes,
      'servings': servings,
      'notes': notes,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Deserializes a [Recipe] from a SQLite row map and optional ingredients list.
  factory Recipe.fromMap(
    Map<String, Object?> map, {
    List<Ingredient> ingredients = const <Ingredient>[],
  }) {
    return Recipe(
      id: map['id'] as String,
      name: (map['name'] as String?) ?? '',
      mealType: MealType.fromKey((map['meal_type'] as String?) ?? 'dinner'),
      prepTimeMinutes: map['prep_time_minutes'] as int?,
      servings: (map['servings'] as int?) ?? 2,
      ingredients: ingredients,
      notes: (map['notes'] as String?) ?? '',
      isFavorite: ((map['is_favorite'] as int?) ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Recipe &&
        other.id == id &&
        other.name == name &&
        other.mealType == mealType &&
        other.prepTimeMinutes == prepTimeMinutes &&
        other.servings == servings &&
        listEquals(other.ingredients, ingredients) &&
        other.notes == notes &&
        other.isFavorite == isFavorite &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        mealType,
        prepTimeMinutes,
        servings,
        Object.hashAll(ingredients),
        notes,
        isFavorite,
        createdAt,
        updatedAt,
      );
}
