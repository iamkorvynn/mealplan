import 'package:material_ui/material_ui.dart';

import '../models/grocery_item.dart';
import '../theme/app_theme.dart';
import '../utils/quantity_formatter.dart';

/// Grocery item row displaying citrus-accented check state, quantity/unit,
/// tags, and breakdown trigger. Supports [largeTarget] for one-handed Shopping Mode.
class GroceryItemTile extends StatelessWidget {
  const GroceryItemTile({
    super.key,
    required this.item,
    required this.onToggleChecked,
    required this.onEdit,
    required this.onDelete,
    this.onShowBreakdown,
    this.largeTarget = false,
  });

  final GroceryItem item;
  final VoidCallback onToggleChecked;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onShowBreakdown;
  final bool largeTarget;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String qtyText = QuantityFormatter.formatWithUnit(
      item.quantity,
      item.unit,
    );

    final Color checkboxActive =
        isDark ? scheme.secondary : AppTheme.citrusOrange;
    final Widget checkboxWidget = Checkbox(
      value: item.isChecked,
      activeColor: checkboxActive,
      checkColor: isDark ? scheme.onSecondary : Colors.white,
      onChanged: (_) => onToggleChecked(),
    );

    return Card(
      color: item.isChecked
          ? scheme.surfaceContainerLow.withValues(alpha: 0.72)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onToggleChecked,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: largeTarget ? 70 : 54),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: largeTarget ? 16 : 10,
              vertical: largeTarget ? 14 : 8,
            ),
            child: Row(
              children: <Widget>[
                largeTarget
                    ? Transform.scale(scale: 1.25, child: checkboxWidget)
                    : checkboxWidget,
                SizedBox(width: largeTarget ? 10 : 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.name,
                        style: (largeTarget
                                ? textTheme.titleLarge
                                : textTheme.bodyLarge)
                            ?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: item.isChecked
                              ? TextDecoration.lineThrough
                              : null,
                          color:
                              item.isChecked ? scheme.onSurfaceVariant : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            qtyText,
                            style: (largeTarget
                                    ? textTheme.titleSmall
                                    : textTheme.bodySmall)
                                ?.copyWith(
                              color: item.isChecked
                                  ? scheme.onSurfaceVariant
                                  : scheme.primary,
                              fontWeight: FontWeight.w700,
                              decoration: item.isChecked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (item.isManual)
                            _TagChip(
                              label: 'Manual',
                              bg: scheme.secondaryContainer,
                              fg: scheme.onSecondaryContainer,
                            ),
                          if (item.isEdited && !item.isManual)
                            _TagChip(
                              label: 'Edited',
                              bg: scheme.tertiaryContainer,
                              fg: scheme.onTertiaryContainer,
                            ),
                          if (!largeTarget &&
                              item.contributions.isNotEmpty &&
                              onShowBreakdown != null)
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: onShowBreakdown,
                              child: _TagChip(
                                label: item.contributions.length == 1
                                    ? '1 meal'
                                    : '${item.contributions.length} meals',
                                bg: scheme.primaryContainer,
                                fg: scheme.onPrimaryContainer,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!largeTarget) ...<Widget>[
                  IconButton(
                    tooltip: 'Edit item',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'Remove item',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
