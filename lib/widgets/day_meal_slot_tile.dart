import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// Displays a single scannable meal slot (Breakfast/Lunch/Dinner/Snack) for a day.
class DayMealSlotTile extends StatelessWidget {
  const DayMealSlotTile({
    super.key,
    required this.mealType,
    required this.meal,
    required this.recipesById,
    required this.onAdd,
    required this.onEdit,
    required this.onMove,
    required this.onDelete,
    this.onSaveAsRecipe,
  });

  final MealType mealType;
  final PlannedMeal? meal;
  final Map<String, Recipe> recipesById;
  final VoidCallback onAdd;
  final VoidCallback onEdit;
  final VoidCallback onMove;
  final VoidCallback onDelete;
  final VoidCallback? onSaveAsRecipe;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color slotColor = AppTheme.mealSlotColor(
      mealType,
      Theme.of(context).brightness,
    );
    final PlannedMeal? current = meal;

    if (current == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onAdd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.75),
            ),
            color: scheme.surface.withValues(alpha: 0.65),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  mealType.icon,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                mealType.label,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 16,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final String title = current.displayTitle(recipesById);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 4, 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: scheme.surfaceContainerLow.withValues(alpha: 0.75),
          border: Border.all(
            color: slotColor.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 4,
              height: 34,
              decoration: BoxDecoration(
                color: slotColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        mealType.label,
                        style: textTheme.labelSmall?.copyWith(
                          color: slotColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· ${current.servings} serv',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (current.isCustom) ...<Widget>[
                        const SizedBox(width: 6),
                        Text(
                          '· Quick',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (current.notes.isNotEmpty)
                    Text(
                      current.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Meal actions',
              onSelected: (String action) {
                switch (action) {
                  case 'edit':
                    onEdit();
                  case 'move':
                    onMove();
                  case 'save_recipe':
                    onSaveAsRecipe?.call();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'move',
                  child: ListTile(
                    leading: Icon(Icons.drive_file_move_outlined),
                    title: Text('Move to slot'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                if (current.isCustom && onSaveAsRecipe != null)
                  const PopupMenuItem<String>(
                    value: 'save_recipe',
                    child: ListTile(
                      leading: Icon(Icons.bookmark_add_outlined),
                      title: Text('Save as recipe'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Remove'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
