import 'package:material_ui/material_ui.dart';

import '../models/grocery_category.dart';

/// Compact aisle category chip for grocery items and ingredient inputs.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
  });

  final GroceryCategory category;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = _colorsFor(scheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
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
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      GroceryCategory.dairy => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      GroceryCategory.meat => (
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
      GroceryCategory.pantry => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      GroceryCategory.other => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
    };
  }
}
