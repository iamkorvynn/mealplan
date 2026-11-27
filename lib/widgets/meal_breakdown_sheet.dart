import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../utils/date_utils.dart';
import '../utils/quantity_formatter.dart';
import 'category_chip.dart';

/// Displays a modal bottom sheet showing which planned meals contributed to [item].
Future<void> showMealBreakdownSheet(
  BuildContext context,
  GroceryItem item,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      final TextTheme textTheme = Theme.of(sheetContext).textTheme;
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      item.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CategoryChip(category: item.category),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Total needed: ${QuantityFormatter.formatWithUnit(item.quantity, item.unit)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Meal breakdown',
                style: textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (item.contributions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Manually added grocery item.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: item.contributions.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final GroceryContribution c = item.contributions[index];
                      final DateTime date = AppDateUtils.parseDateKey(c.dateKey);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(c.mealType.icon, color: scheme.primary),
                        title: Text(
                          c.mealTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${AppDateUtils.formatDayHeader(date)} · ${c.mealType.label}',
                        ),
                        trailing: Text(
                          QuantityFormatter.formatWithUnit(c.quantity, c.unit),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
