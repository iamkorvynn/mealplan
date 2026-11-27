/// Formatting and parsing helpers for ingredient quantities.
class QuantityFormatter {
  QuantityFormatter._();

  /// Formats a numeric [quantity] cleanly without trailing `.0`.
  static String format(double quantity) {
    if (quantity.isNaN || quantity.isInfinite) {
      return '0';
    }
    final double roundedInt = quantity.roundToDouble();
    if ((quantity - roundedInt).abs() < 0.0001) {
      return roundedInt.toInt().toString();
    }
    String text = quantity.toStringAsFixed(2);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }

  /// Combines formatted [quantity] with an optional [unit].
  static String formatWithUnit(double quantity, String unit) {
    final String qty = format(quantity);
    final String cleanUnit = unit.trim();
    if (cleanUnit.isEmpty) {
      return qty;
    }
    return '$qty $cleanUnit';
  }

  /// Parses decimal numbers (`1.5`), fractions (`1/2`), or mixed numbers (`1 1/2`).
  static double? parse(String raw) {
    final String input = raw.trim();
    if (input.isEmpty) return null;

    final double? direct = double.tryParse(input);
    if (direct != null) {
      return direct.isFinite ? direct : null;
    }

    // Handle mixed number e.g. "1 1/2"
    final List<String> parts = input.split(RegExp(r'\s+'));
    if (parts.length == 2) {
      final double? whole = double.tryParse(parts[0]);
      final double? frac = _parseFraction(parts[1]);
      if (whole != null && frac != null) {
        return whole >= 0 ? whole + frac : whole - frac;
      }
      return null;
    }

    if (parts.length == 1) {
      return _parseFraction(parts[0]);
    }
    return null;
  }

  static double? _parseFraction(String token) {
    final List<String> slashParts = token.split('/');
    if (slashParts.length != 2) return null;
    final double? numVal = double.tryParse(slashParts[0].trim());
    final double? denVal = double.tryParse(slashParts[1].trim());
    if (numVal == null || denVal == null || denVal == 0) {
      return null;
    }
    return numVal / denVal;
  }
}
