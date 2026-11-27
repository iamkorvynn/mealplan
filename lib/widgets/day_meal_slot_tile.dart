import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Displays a single meal slot (Breakfast/Lunch/Dinner/Snack) for a day.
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
    final PlannedMeal? current = meal;

    if (current == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onAdd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
            color: scheme.surface,
          ),
          child: Row(
            children: <Widget>[
              Icon(mealType.icon, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Text(
                mealType.label,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(Icons.add_circle_outline, size: 18, color: scheme.primary),
            ],
          ),
        ),
      );
    }

    final String title = current.displayTitle(recipesById);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(mealType.icon, size: 18, color: scheme.primary),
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
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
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
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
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
