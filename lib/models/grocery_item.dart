import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../utils/quantity_formatter.dart';
import 'grocery_category.dart';
import 'grocery_contribution.dart';

/// An aggregated or manually added item on a week's grocery list.
class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.weekStartKey,
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
    required this.normalizedUnit,
    required this.category,
    this.isChecked = false,
    this.isManual = false,
    this.isEdited = false,
    this.contributions = const <GroceryContribution>[],
    required this.createdAt,
  });

  final String id;
  final String weekStartKey;
  final String name;
  final String normalizedName;
  final double quantity;
  final String unit;
  final String normalizedUnit;
  final GroceryCategory category;
  final bool isChecked;
  final bool isManual;
  final bool isEdited;
  final List<GroceryContribution> contributions;
  final DateTime createdAt;

  /// Canonical grouping key combining normalized ingredient name and unit.
  String get aggregationKey => '$normalizedName::$normalizedUnit';

  /// Formatted quantity and unit text for display.
  String get formattedQuantity =>
      QuantityFormatter.formatWithUnit(quantity, unit);

  /// Number of distinct planned meals contributing to this item.
  int get mealCount => contributions.length;

  /// Creates a copy with selectively updated fields.
  GroceryItem copyWith({
    String? id,
    String? weekStartKey,
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    String? normalizedUnit,
    GroceryCategory? category,
    bool? isChecked,
    bool? isManual,
    bool? isEdited,
    List<GroceryContribution>? contributions,
    DateTime? createdAt,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      weekStartKey: weekStartKey ?? this.weekStartKey,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      normalizedUnit: normalizedUnit ?? this.normalizedUnit,
      category: category ?? this.category,
      isChecked: isChecked ?? this.isChecked,
      isManual: isManual ?? this.isManual,
      isEdited: isEdited ?? this.isEdited,
      contributions: contributions ?? this.contributions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Serializes this grocery item into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'week_start_key': weekStartKey,
      'name': name,
      'normalized_name': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'normalized_unit': normalizedUnit,
      'category': category.key,
      'is_checked': isChecked ? 1 : 0,
      'is_manual': isManual ? 1 : 0,
      'is_edited': isEdited ? 1 : 0,
      'contributions_json': jsonEncode(
        contributions.map((GroceryContribution c) => c.toJson()).toList(),
      ),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Deserializes a [GroceryItem] from a SQLite row map.
  factory GroceryItem.fromMap(Map<String, Object?> map) {
    final String rawJson = (map['contributions_json'] as String?) ?? '[]';
    final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
    final List<GroceryContribution> contribs = decoded
        .whereType<Map<String, dynamic>>()
        .map(GroceryContribution.fromJson)
        .toList();

    return GroceryItem(
      id: map['id'] as String,
      weekStartKey: map['week_start_key'] as String,
      name: (map['name'] as String?) ?? '',
      normalizedName: (map['normalized_name'] as String?) ?? '',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: (map['unit'] as String?) ?? '',
      normalizedUnit: (map['normalized_unit'] as String?) ?? '',
      category: GroceryCategory.fromKey((map['category'] as String?) ?? 'other'),
      isChecked: ((map['is_checked'] as int?) ?? 0) == 1,
      isManual: ((map['is_manual'] as int?) ?? 0) == 1,
      isEdited: ((map['is_edited'] as int?) ?? 0) == 1,
      contributions: contribs,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GroceryItem &&
        other.id == id &&
        other.weekStartKey == weekStartKey &&
        other.name == name &&
        other.normalizedName == normalizedName &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.normalizedUnit == normalizedUnit &&
        other.category == category &&
        other.isChecked == isChecked &&
        other.isManual == isManual &&
        other.isEdited == isEdited &&
        listEquals(other.contributions, contributions) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        weekStartKey,
        name,
        normalizedName,
        quantity,
        unit,
        normalizedUnit,
        category,
        isChecked,
        isManual,
        isEdited,
        Object.hashAll(contributions),
        createdAt,
      );
}
