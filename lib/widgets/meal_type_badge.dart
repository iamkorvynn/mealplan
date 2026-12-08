import 'package:material_ui/material_ui.dart';

import '../models/meal_type.dart';
import '../theme/app_theme.dart';

/// Compact pill badge displaying a [MealType] with matching icon and Warm Kitchen tint.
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
    final Color accent = AppTheme.mealSlotColor(
      mealType,
      Theme.of(context).brightness,
    );
    final (Color bg, Color fg) = _colorsFor(scheme, accent);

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
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colorsFor(ColorScheme scheme, Color accent) {
    return switch (mealType) {
      MealType.breakfast => (
          scheme.tertiaryContainer.withValues(alpha: 0.75),
          scheme.onTertiaryContainer,
        ),
      MealType.lunch => (
          scheme.primaryContainer.withValues(alpha: 0.75),
          scheme.onPrimaryContainer,
        ),
      MealType.dinner => (
          scheme.secondaryContainer.withValues(alpha: 0.75),
          scheme.onSecondaryContainer,
        ),
      MealType.snack => (
          accent.withValues(alpha: 0.16),
          scheme.onSurfaceVariant,
        ),
    };
  }
}
