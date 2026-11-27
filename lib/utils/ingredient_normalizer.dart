/// Normalization utilities for ingredient names and units.
class IngredientNormalizer {
  IngredientNormalizer._();

  /// Trims, collapses internal spaces, and lowercases an ingredient name.
  static String normalizeName(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Trims, collapses internal spaces, and lowercases a unit string.
  static String normalizeUnit(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Cleans whitespace for user-facing display without forcing lowercase.
  static String formatDisplayName(String raw) {
    final String collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.isEmpty) return '';
    if (collapsed == collapsed.toLowerCase()) {
      return collapsed[0].toUpperCase() + collapsed.substring(1);
    }
    return collapsed;
  }

  /// Builds a canonical grouping key requiring both normalized name and unit to match.
  static String aggregationKey(String name, String unit) {
    return '${normalizeName(name)}::${normalizeUnit(unit)}';
  }
}
