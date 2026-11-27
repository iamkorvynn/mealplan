import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/category_guesser.dart';
import '../utils/date_utils.dart';
import '../utils/quantity_formatter.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/grocery_item_tile.dart';
import '../widgets/meal_breakdown_sheet.dart';
import 'shopping_mode_screen.dart';

/// Auto-generated weekly grocery list grouped by aisle category, with search,
/// hide-checked filter, manual additions, quantity edits, per-meal breakdown,
/// and Shopping Mode launch.
class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _hideChecked = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddItemDialog(BuildContext context) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController qtyCtrl = TextEditingController(text: '1');
    final TextEditingController unitCtrl = TextEditingController(text: 'pcs');
    GroceryCategory category = GroceryCategory.other;
    bool manualCategory = false;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Add Grocery Item'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(labelText: 'Item name'),
                        onChanged: (String value) {
                          if (!manualCategory) {
                            setDialogState(() {
                              category = CategoryGuesser.guess(value);
                            });
                          }
                        },
                        validator: (String? v) =>
                            Validators.requiredText(v, fieldName: 'Item name'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: qtyCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Qty',
                              ),
                              validator: Validators.positiveQuantity,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: unitCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<GroceryCategory>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: GroceryCategory.values.map((GroceryCategory c) {
                          return DropdownMenuItem<GroceryCategory>(
                            value: c,
                            child: Text(c.label),
                          );
                        }).toList(),
                        onChanged: (GroceryCategory? value) {
                          if (value != null) {
                            setDialogState(() {
                              category = value;
                              manualCategory = true;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      final double qty = QuantityFormatter.parse(qtyCtrl.text) ?? 1.0;
      await widget.controller.addManualGroceryItem(
        name: nameCtrl.text.trim(),
        quantity: qty,
        unit: unitCtrl.text.trim(),
        category: category,
      );
    }

    nameCtrl.dispose();
    qtyCtrl.dispose();
    unitCtrl.dispose();
  }

  Future<void> _showEditItemDialog(
    BuildContext context,
    GroceryItem item,
  ) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController qtyCtrl = TextEditingController(
      text: QuantityFormatter.format(item.quantity),
    );
    final TextEditingController unitCtrl = TextEditingController(
      text: item.unit,
    );
    GroceryCategory category = item.category;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text('Edit ${item.name}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: qtyCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                              ),
                              validator: Validators.positiveQuantity,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: unitCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<GroceryCategory>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: GroceryCategory.values.map((GroceryCategory c) {
                          return DropdownMenuItem<GroceryCategory>(
                            value: c,
                            child: Text(c.label),
                          );
                        }).toList(),
                        onChanged: (GroceryCategory? value) {
                          if (value != null) {
                            setDialogState(() => category = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      final double qty = QuantityFormatter.parse(qtyCtrl.text) ?? item.quantity;
      await widget.controller.updateGroceryItemQuantity(
        item: item,
        newQuantity: qty,
        newUnit: unitCtrl.text.trim(),
        newCategory: category,
      );
    }

    qtyCtrl.dispose();
    unitCtrl.dispose();
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Clear Grocery List',
      message: 'Remove all grocery items for this week?',
      confirmLabel: 'Clear',
      isDestructive: true,
    );
    if (confirmed) {
      await widget.controller.clearAllGroceryItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<GroceryItem> allItems = widget.controller.groceryItems;
    final String query = _searchCtrl.text.trim().toLowerCase();

    final List<GroceryItem> visibleItems = allItems.where((GroceryItem item) {
      if (_hideChecked && item.isChecked) return false;
      if (query.isEmpty) return true;
      return item.normalizedName.contains(query);
    }).toList();

    final Map<GroceryCategory, List<GroceryItem>> grouped =
        <GroceryCategory, List<GroceryItem>>{};
    for (final GroceryItem item in visibleItems) {
      grouped.putIfAbsent(item.category, () => <GroceryItem>[]).add(item);
    }

    final int total = widget.controller.totalGroceryCount;
    final int checked = widget.controller.checkedGroceryCount;
    final bool allChecked = total > 0 && checked == total;

    return Scaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Week of ${AppDateUtils.formatWeekRange(widget.controller.selectedWeekStart)}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                total == 0
                                    ? 'No grocery items'
                                    : '$checked of $total bought',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: allItems.isEmpty
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ShoppingModeScreen(
                                        controller: widget.controller,
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: const Text('Shop'),
                        ),
                      ],
                    ),
                    if (total > 0) ...<Widget>[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: checked / total,
                          minHeight: 8,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: () =>
                              widget.controller.regenerateGroceryList(
                            preserveEdits: false,
                          ),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Regenerate'),
                        ),
                        if (total > 0)
                          OutlinedButton.icon(
                            onPressed: () => widget.controller
                                .setAllGroceryItemsChecked(!allChecked),
                            icon: Icon(
                              allChecked
                                  ? Icons.remove_done
                                  : Icons.done_all,
                              size: 18,
                            ),
                            label: Text(allChecked ? 'Uncheck All' : 'Check All'),
                          ),
                        if (checked > 0)
                          OutlinedButton.icon(
                            onPressed: widget.controller.clearCheckedGroceryItems,
                            icon: const Icon(
                              Icons.cleaning_services_outlined,
                              size: 18,
                            ),
                            label: const Text('Clear Checked'),
                          ),
                        if (total > 0)
                          TextButton.icon(
                            onPressed: () => _confirmClearAll(context),
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              size: 18,
                            ),
                            label: const Text('Clear All'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (allItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Filter grocery items...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        isDense: true,
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear filter',
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Hide bought'),
                    selected: _hideChecked,
                    onSelected: (bool v) => setState(() => _hideChecked = v),
                  ),
                ],
              ),
            ),
          Expanded(
            child: visibleItems.isEmpty
                ? EmptyStateView(
                    icon: Icons.shopping_cart_outlined,
                    title: allItems.isEmpty
                        ? 'Grocery list is empty'
                        : 'No matching items',
                    subtitle: allItems.isEmpty
                        ? 'Plan meals with saved recipes for this week to auto-generate ingredients, or add items manually.'
                        : 'Adjust your filter or unhide bought items.',
                    actionLabel: allItems.isEmpty ? 'Add Item' : null,
                    onAction: allItems.isEmpty
                        ? () => _showAddItemDialog(context)
                        : null,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    children: GroceryCategory.values
                        .where(
                          (GroceryCategory cat) =>
                              (grouped[cat] ?? <GroceryItem>[]).isNotEmpty,
                        )
                        .map((GroceryCategory cat) {
                      final List<GroceryItem> catItems = grouped[cat]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Row(
                              children: <Widget>[
                                Icon(cat.icon, size: 18, color: scheme.primary),
                                const SizedBox(width: 8),
                                Text(
                                  cat.label,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '(${catItems.length})',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...catItems.map((GroceryItem item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GroceryItemTile(
                                item: item,
                                onToggleChecked: () => widget.controller
                                    .toggleGroceryItemChecked(item),
                                onEdit: () =>
                                    _showEditItemDialog(context, item),
                                onDelete: () =>
                                    widget.controller.deleteGroceryItem(item.id),
                                onShowBreakdown: item.contributions.isEmpty
                                    ? null
                                    : () => showMealBreakdownSheet(
                                          context,
                                          item,
                                        ),
                              ),
                            );
                          }),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
