import 'quantity_formatter.dart';

/// Form field validation helpers for MealPlan forms.
class Validators {
  Validators._();

  /// Validates that a text field is non-empty after trimming.
  static String? requiredText(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a required positive integer within `[min, max]`.
  static String? positiveInt(
    String? value, {
    String fieldName = 'Value',
    int min = 1,
    int max = 999,
  }) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return '$fieldName is required';
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < min || parsed > max) {
      return 'Must be between $min and $max';
    }
    return null;
  }

  /// Validates an optional non-negative integer within `[0, max]`.
  static String? optionalNonNegativeInt(
    String? value, {
    String fieldName = 'Value',
    int max = 1440,
  }) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < 0 || parsed > max) {
      return '$fieldName must be 0–$max';
    }
    return null;
  }

  /// Validates a positive numeric or fractional quantity.
  static String? positiveQuantity(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Qty required';
    }
    final double? parsed = QuantityFormatter.parse(text);
    if (parsed == null || parsed <= 0) {
      return 'Enter > 0';
    }
    return null;
  }
}
