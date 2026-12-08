import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/category_guesser.dart';
import '../utils/quantity_formatter.dart';
import '../utils/validators.dart';

class _IngredientDraft {
  _IngredientDraft({
    this.id,
    String name = '',
    String quantity = '1',
    String unit = 'pcs',
    this.category = GroceryCategory.other,
    this.categoryManuallyPicked = false,
  })  : nameCtrl = TextEditingController(text: name),
        qtyCtrl = TextEditingController(text: quantity),
        unitCtrl = TextEditingController(text: unit);

  final String? id;
  final TextEditingController nameCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController unitCtrl;
  GroceryCategory category;
  bool categoryManuallyPicked;

  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
    unitCtrl.dispose();
  }
}

/// Add/Edit form for [Recipe] using Warm Kitchen section cards inside
/// `SingleChildScrollView + Column` so off-screen fields always validate on save.
class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({
    super.key,
    required this.controller,
    this.existingRecipe,
    this.initialMealType,
  });

  final MealPlanController controller;
  final Recipe? existingRecipe;
  final MealType? initialMealType;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _prepTimeCtrl;
  late final TextEditingController _servingsCtrl;
  late final TextEditingController _notesCtrl;

  late MealType _mealType;
  late bool _isFavorite;
  final List<_IngredientDraft> _ingredients = <_IngredientDraft>[];
  bool _saving = false;

  bool get _isEditing => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    final Recipe? existing = widget.existingRecipe;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _prepTimeCtrl = TextEditingController(
      text: existing?.prepTimeMinutes?.toString() ?? '',
    );
    _servingsCtrl = TextEditingController(
      text: (existing?.servings ?? widget.controller.settings.defaultServings)
          .toString(),
    );
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');
    _mealType =
        existing?.mealType ?? widget.initialMealType ?? MealType.dinner;
    _isFavorite = existing?.isFavorite ?? false;

    if (existing != null && existing.ingredients.isNotEmpty) {
      for (final Ingredient ing in existing.ingredients) {
        _ingredients.add(
          _IngredientDraft(
            id: ing.id,
            name: ing.name,
            quantity: QuantityFormatter.format(ing.quantity),
            unit: ing.unit,
            category: ing.category,
            categoryManuallyPicked: true,
          ),
        );
      }
    } else {
      _ingredients.add(_IngredientDraft());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _prepTimeCtrl.dispose();
    _servingsCtrl.dispose();
    _notesCtrl.dispose();
    for (final _IngredientDraft draft in _ingredients) {
      draft.dispose();
    }
    super.dispose();
  }

  void _addIngredientRow() {
    setState(() {
      _ingredients.add(_IngredientDraft());
    });
  }

  void _removeIngredientRow(int index) {
    setState(() {
      final _IngredientDraft removed = _ingredients.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    try {
      final int? prepTime = _prepTimeCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_prepTimeCtrl.text.trim());
      final int servings =
          int.tryParse(_servingsCtrl.text.trim()) ??
          widget.controller.settings.defaultServings;

      final List<Ingredient> builtIngredients = _ingredients.map((
        _IngredientDraft draft,
      ) {
        final double qty = QuantityFormatter.parse(draft.qtyCtrl.text) ?? 1.0;
        return Ingredient(
          id: draft.id,
          name: draft.nameCtrl.text.trim(),
          quantity: qty,
          unit: draft.unitCtrl.text.trim(),
          category: draft.category,
        );
      }).toList();

      if (_isEditing) {
        final Recipe updated = widget.existingRecipe!.copyWith(
          name: _nameCtrl.text.trim(),
          mealType: _mealType,
          prepTimeMinutes: prepTime,
          clearPrepTime: prepTime == null,
          servings: servings,
          ingredients: builtIngredients,
          notes: _notesCtrl.text.trim(),
          isFavorite: _isFavorite,
        );
        await widget.controller.updateRecipe(updated);
        if (mounted) {
          Navigator.of(context).pop(updated);
        }
      } else {
        final Recipe created = await widget.controller.addRecipe(
          name: _nameCtrl.text.trim(),
          mealType: _mealType,
          prepTimeMinutes: prepTime,
          servings: servings,
          ingredients: builtIngredients,
          notes: _notesCtrl.text.trim(),
          isFavorite: _isFavorite,
        );
        if (mounted) {
          Navigator.of(context).pop(created);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Recipe' : 'New Recipe',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: _isFavorite ? 'Unfavorite' : 'Favorite',
            icon: Icon(
              _isFavorite ? Icons.star : Icons.star_border,
              color: _isFavorite ? scheme.tertiary : null,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Basic Info card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _SectionHeader(
                        icon: Icons.restaurant_outlined,
                        iconBg: scheme.primaryContainer.withValues(alpha: 0.7),
                        iconFg: scheme.primary,
                        title: 'Basic Info',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Recipe name',
                          hintText: 'e.g. Lemon Herb Chicken',
                        ),
                        validator: (String? v) =>
                            Validators.requiredText(v, fieldName: 'Recipe name'),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Meal Type',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: MealType.values.map((MealType type) {
                          return ChoiceChip(
                            avatar: Icon(type.icon, size: 16),
                            label: Text(type.label),
                            selected: _mealType == type,
                            onSelected: (_) =>
                                setState(() => _mealType = type),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _servingsCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Servings',
                              ),
                              validator: (String? v) => Validators.positiveInt(
                                v,
                                fieldName: 'Servings',
                                min: AppConstants.minServings,
                                max: AppConstants.maxServings,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _prepTimeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Prep time (min)',
                                hintText: 'Optional',
                              ),
                              validator: (String? v) =>
                                  Validators.optionalNonNegativeInt(
                                v,
                                fieldName: 'Prep time',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Ingredients section card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _SectionHeader(
                              icon: Icons.shopping_basket_outlined,
                              iconBg: scheme.secondaryContainer.withValues(
                                alpha: 0.7,
                              ),
                              iconFg: scheme.secondary,
                              title: 'Ingredients',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_ingredients.length} items',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...List<Widget>.generate(_ingredients.length, (
                        int index,
                      ) {
                        final _IngredientDraft draft = _ingredients[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Text(
                                      'Ingredient ${index + 1}',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (_ingredients.length > 1)
                                      IconButton(
                                        tooltip: 'Remove ingredient',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _removeIngredientRow(index),
                                      ),
                                  ],
                                ),
                                TextFormField(
                                  controller: draft.nameCtrl,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Ingredient name',
                                    hintText: 'e.g. Chicken breast',
                                  ),
                                  onChanged: (String value) {
                                    if (!draft.categoryManuallyPicked) {
                                      setState(() {
                                        draft.category =
                                            CategoryGuesser.guess(value);
                                      });
                                    }
                                  },
                                  validator: (String? v) =>
                                      Validators.requiredText(
                                    v,
                                    fieldName: 'Ingredient name',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        controller: draft.qtyCtrl,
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
                                      flex: 2,
                                      child: TextFormField(
                                        controller: draft.unitCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Unit',
                                          hintText: 'g, cup, pcs',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 3,
                                      child: DropdownButtonFormField<
                                          GroceryCategory>(
                                        initialValue: draft.category,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Category',
                                        ),
                                        items: GroceryCategory.values
                                            .map((GroceryCategory cat) {
                                          return DropdownMenuItem<
                                              GroceryCategory>(
                                            value: cat,
                                            child: Text(
                                              cat.label,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (GroceryCategory? value) {
                                          if (value != null) {
                                            setState(() {
                                              draft.category = value;
                                              draft.categoryManuallyPicked =
                                                  true;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      OutlinedButton.icon(
                        onPressed: _addIngredientRow,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Ingredient'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notes / steps card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _SectionHeader(
                        icon: Icons.format_list_numbered_outlined,
                        iconBg: scheme.tertiaryContainer.withValues(alpha: 0.7),
                        iconFg: scheme.tertiary,
                        title: 'Preparation Notes',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText: 'Cooking instructions or storage tips',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_isEditing ? 'Update Recipe' : 'Save Recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: iconFg),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
