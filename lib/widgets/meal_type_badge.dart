import 'package:material_ui/material_ui.dart';

import '../models/meal_type.dart';

/// Compact pill badge displaying a [MealType] with matching icon and tint.
class MealTypeBadge extends StatelessWidget {
  const MealTypeBadge({
    super.key,
    required this.mealType,
    this.compact = false,
  });

  final MealType mealType;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = _colorsFor(scheme);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(mealType.icon, size: compact ? 13 : 15, color: fg),
          const SizedBox(width: 4),
          Text(
            compact ? mealType.shortLabel : mealType.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colorsFor(ColorScheme scheme) {
    return switch (mealType) {
      MealType.breakfast => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      MealType.lunch => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      MealType.dinner => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      MealType.snack => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
    };
  }
}
