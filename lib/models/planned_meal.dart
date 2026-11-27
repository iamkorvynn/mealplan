import 'meal_type.dart';
import 'recipe.dart';

/// A meal assigned to a specific date and [MealType] slot in the weekly plan.
class PlannedMeal {
  const PlannedMeal({
    required this.id,
    required this.dateKey,
    required this.mealType,
    this.recipeId,
    this.customTitle,
    this.notes = '',
    this.servings = 2,
    required this.createdAt,
  });

  final String id;
  final String dateKey;
  final MealType mealType;
  final String? recipeId;
  final String? customTitle;
  final String notes;
  final int servings;
  final DateTime createdAt;

  /// Whether this planned meal is a quick custom entry rather than a saved recipe.
  bool get isCustom => recipeId == null;

  /// Canonical `dateKey::mealType` identifier for slot occupancy checks.
  String get slotKey => '$dateKey::${mealType.key}';

  /// Whether this planned meal is scheduled for [targetDateKey].
  bool isForDate(String targetDateKey) => dateKey == targetDateKey;

  /// Resolves the title using [recipesById] or falls back to [customTitle].
  String displayTitle(Map<String, Recipe> recipesById) {
    if (recipeId != null) {
      final Recipe? recipe = recipesById[recipeId];
      if (recipe != null) return recipe.name;
    }
    final String title = (customTitle ?? '').trim();
    return title.isEmpty ? 'Quick Meal' : title;
  }

  /// Creates a copy with selectively updated fields.
  PlannedMeal copyWith({
    String? id,
    String? dateKey,
    MealType? mealType,
    String? recipeId,
    bool clearRecipeId = false,
    String? customTitle,
    bool clearCustomTitle = false,
    String? notes,
    int? servings,
    DateTime? createdAt,
  }) {
    return PlannedMeal(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      mealType: mealType ?? this.mealType,
      recipeId: clearRecipeId ? null : (recipeId ?? this.recipeId),
      customTitle: clearCustomTitle ? null : (customTitle ?? this.customTitle),
      notes: notes ?? this.notes,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Serializes this planned meal into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'date_key': dateKey,
      'meal_type': mealType.key,
      'recipe_id': recipeId,
      'custom_title': customTitle,
      'notes': notes,
      'servings': servings,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Deserializes a [PlannedMeal] from a SQLite row map.
  factory PlannedMeal.fromMap(Map<String, Object?> map) {
    return PlannedMeal(
      id: map['id'] as String,
      dateKey: map['date_key'] as String,
      mealType: MealType.fromKey((map['meal_type'] as String?) ?? 'dinner'),
      recipeId: map['recipe_id'] as String?,
      customTitle: map['custom_title'] as String?,
      notes: (map['notes'] as String?) ?? '',
      servings: (map['servings'] as int?) ?? 2,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlannedMeal &&
        other.id == id &&
        other.dateKey == dateKey &&
        other.mealType == mealType &&
        other.recipeId == recipeId &&
        other.customTitle == customTitle &&
        other.notes == notes &&
        other.servings == servings &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        dateKey,
        mealType,
        recipeId,
        customTitle,
        notes,
        servings,
        createdAt,
      );
}
