import 'package:material_ui/material_ui.dart';

import '../models/grocery_category.dart';
import '../theme/app_theme.dart';

/// Compact aisle category chip with food-category color dot for grocery items
/// and ingredient inputs.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
  });

  final GroceryCategory category;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color dotColor = AppTheme.categoryDotColor(
      category,
      Theme.of(context).brightness,
    );
    final (Color bg, Color fg) = _colorsFor(scheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Icon(category.icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            category.label,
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
    return switch (category) {
      GroceryCategory.produce => (
          scheme.primaryContainer.withValues(alpha: 0.7),
          scheme.onPrimaryContainer,
        ),
      GroceryCategory.dairy => (
          scheme.tertiaryContainer.withValues(alpha: 0.7),
          scheme.onTertiaryContainer,
        ),
      GroceryCategory.meat => (
          scheme.secondaryContainer.withValues(alpha: 0.7),
          scheme.onSecondaryContainer,
        ),
      GroceryCategory.pantry => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
      GroceryCategory.other => (
          scheme.surfaceContainerHighest.withValues(alpha: 0.8),
          scheme.onSurfaceVariant,
        ),
    };
  }
}
