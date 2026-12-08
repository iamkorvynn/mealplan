import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../utils/category_guesser.dart';
import '../utils/date_utils.dart';
import '../utils/quantity_formatter.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/grocery_item_tile.dart';
import '../widgets/meal_breakdown_sheet.dart';
import 'shopping_mode_screen.dart';

/// Auto-generated weekly grocery list grouped by aisle category with food-category
/// color dots, progress header, search, hide-checked filter, manual additions,
/// quantity edits, per-meal breakdown, and Shopping Mode launch.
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
    final ({
      String name,
      double quantity,
      String unit,
      GroceryCategory category,
    })? result = await showDialog<
        ({
          String name,
          double quantity,
          String unit,
          GroceryCategory category,
        })>(
      context: context,
      builder: (_) => const _AddGroceryItemDialog(),
    );

    if (result != null) {
      await widget.controller.addManualGroceryItem(
        name: result.name,
        quantity: result.quantity,
        unit: result.unit,
        category: result.category,
      );
    }
  }

  Future<void> _showEditItemDialog(
    BuildContext context,
    GroceryItem item,
  ) async {
    final ({
      double quantity,
      String unit,
      GroceryCategory category,
    })? result = await showDialog<
        ({
          double quantity,
          String unit,
          GroceryCategory category,
        })>(
      context: context,
      builder: (_) => _EditGroceryItemDialog(item: item),
    );

    if (result != null) {
      await widget.controller.updateGroceryItemQuantity(
        item: item,
        newQuantity: result.quantity,
        newUnit: result.unit,
        newCategory: result.category,
      );
    }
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
    final Brightness brightness = Theme.of(context).brightness;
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
    final int progressPct = total == 0 ? 0 : ((checked / total) * 100).round();

    return Scaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                              const SizedBox(height: 3),
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      total == 0
                                          ? 'No grocery items'
                                          : '$checked of $total bought',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (total > 0) ...<Widget>[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '$progressPct%',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: scheme.onPrimaryContainer,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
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
                      final Color dotColor = AppTheme.categoryDotColor(
                        cat,
                        brightness,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: dotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(cat.icon, size: 17, color: scheme.primary),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '(${catItems.length})',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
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

class _AddGroceryItemDialog extends StatefulWidget {
  const _AddGroceryItemDialog();

  @override
  State<_AddGroceryItemDialog> createState() => _AddGroceryItemDialogState();
}

class _AddGroceryItemDialogState extends State<_AddGroceryItemDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  final TextEditingController _unitCtrl = TextEditingController(text: 'pcs');
  GroceryCategory _category = GroceryCategory.other;
  bool _manualCategory = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Grocery Item'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Item name'),
                onChanged: (String value) {
                  if (!_manualCategory) {
                    setState(() {
                      _category = CategoryGuesser.guess(value);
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
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Qty'),
                      validator: Validators.positiveQuantity,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _unitCtrl,
                      decoration: const InputDecoration(labelText: 'Unit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroceryCategory>(
                initialValue: _category,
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
                    setState(() {
                      _category = value;
                      _manualCategory = true;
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                name: _nameCtrl.text.trim(),
                quantity: QuantityFormatter.parse(_qtyCtrl.text) ?? 1.0,
                unit: _unitCtrl.text.trim(),
                category: _category,
              ));
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _EditGroceryItemDialog extends StatefulWidget {
  const _EditGroceryItemDialog({required this.item});

  final GroceryItem item;

  @override
  State<_EditGroceryItemDialog> createState() => _EditGroceryItemDialogState();
}

class _EditGroceryItemDialogState extends State<_EditGroceryItemDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _unitCtrl;
  late GroceryCategory _category;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
      text: QuantityFormatter.format(widget.item.quantity),
    );
    _unitCtrl = TextEditingController(text: widget.item.unit);
    _category = widget.item.category;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.item.name}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      validator: Validators.positiveQuantity,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _unitCtrl,
                      decoration: const InputDecoration(labelText: 'Unit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroceryCategory>(
                initialValue: _category,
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
                    setState(() => _category = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                quantity: QuantityFormatter.parse(_qtyCtrl.text) ??
                    widget.item.quantity,
                unit: _unitCtrl.text.trim(),
                category: _category,
              ));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
