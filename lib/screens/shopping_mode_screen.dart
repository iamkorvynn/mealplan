import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/grocery_item_tile.dart';

/// Focused one-handed checklist screen for in-store shopping with oversized
/// citrus-orange checkboxes, large tap targets, live progress (`X of Y bought`
/// and `N / Y left`), and a "Clear Checked" action.
class ShoppingModeScreen extends StatelessWidget {
  const ShoppingModeScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final List<GroceryItem> allItems = controller.groceryItems;
        final List<GroceryItem> remaining =
            allItems.where((GroceryItem i) => !i.isChecked).toList();
        final List<GroceryItem> checked =
            allItems.where((GroceryItem i) => i.isChecked).toList();

        final int total = allItems.length;
        final int bought = checked.length;
        final double progress = total == 0 ? 0.0 : bought / total;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Shopping Mode',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: <Widget>[
              if (total > 0)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${remaining.length} / $total left',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              if (bought > 0)
                TextButton.icon(
                  onPressed: controller.clearCheckedGroceryItems,
                  icon: const Icon(Icons.cleaning_services_outlined),
                  label: const Text('Clear Checked'),
                ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          '$bought of $total bought',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(progress * 100).round()}%',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? scheme.secondary
                            : AppTheme.citrusOrange,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: allItems.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.check_circle_outline,
                        title: 'Nothing left to buy',
                        subtitle:
                            'Add items on the Grocery List or plan meals for this week.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          if (remaining.isNotEmpty) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'To Buy (${remaining.length})',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...remaining.map((GroceryItem item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: GroceryItemTile(
                                  item: item,
                                  largeTarget: true,
                                  onToggleChecked: () =>
                                      controller.toggleGroceryItemChecked(item),
                                  onEdit: () {},
                                  onDelete: () {},
                                ),
                              );
                            }),
                          ],
                          if (checked.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                Text(
                                  'Bought (${checked.length})',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed:
                                      controller.clearCheckedGroceryItems,
                                  child: const Text('Clear Checked'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...checked.map((GroceryItem item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: GroceryItemTile(
                                  item: item,
                                  largeTarget: true,
                                  onToggleChecked: () =>
                                      controller.toggleGroceryItemChecked(item),
                                  onEdit: () {},
                                  onDelete: () {},
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
