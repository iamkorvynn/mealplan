import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/validators.dart';
import '../widgets/meal_type_badge.dart';
import 'recipe_form_screen.dart';

/// Opens a modal sheet to add either a saved recipe or a quick custom meal
/// into the given [dateKey] and [mealType] slot.
Future<void> showSlotPickerSheet(
  BuildContext context, {
  required MealPlanController controller,
  required String dateKey,
  required MealType mealType,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return _SlotPickerSheetBody(
        controller: controller,
        dateKey: dateKey,
        mealType: mealType,
      );
    },
  );
}

class _SlotPickerSheetBody extends StatefulWidget {
  const _SlotPickerSheetBody({
    required this.controller,
    required this.dateKey,
    required this.mealType,
  });

  final MealPlanController controller;
  final String dateKey;
  final MealType mealType;

  @override
  State<_SlotPickerSheetBody> createState() => _SlotPickerSheetBodyState();
}

class _SlotPickerSheetBodyState extends State<_SlotPickerSheetBody> {
  bool _isQuickMeal = false;
  String _searchQuery = '';
  bool _filterBySlotType = false;

  final GlobalKey<FormState> _quickFormKey = GlobalKey<FormState>();
  final TextEditingController _customTitleCtrl = TextEditingController();
  final TextEditingController _customNotesCtrl = TextEditingController();
  late final TextEditingController _customServingsCtrl;

  @override
  void initState() {
    super.initState();
    _customServingsCtrl = TextEditingController(
      text: widget.controller.settings.defaultServings.toString(),
    );
  }

  @override
  void dispose() {
    _customTitleCtrl.dispose();
    _customNotesCtrl.dispose();
    _customServingsCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectRecipe(Recipe recipe) async {
    await widget.controller.addPlannedMeal(
      dateKey: widget.dateKey,
      mealType: widget.mealType,
      recipeId: recipe.id,
      servings: recipe.servings,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitQuickMeal() async {
    if (!(_quickFormKey.currentState?.validate() ?? false)) return;
    final int servings =
        int.tryParse(_customServingsCtrl.text.trim()) ??
        widget.controller.settings.defaultServings;

    await widget.controller.addPlannedMeal(
      dateKey: widget.dateKey,
      mealType: widget.mealType,
      customTitle: _customTitleCtrl.text.trim(),
      notes: _customNotesCtrl.text.trim(),
      servings: servings,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _createRecipeAndReturn() async {
    final Recipe? created = await Navigator.of(context).push<Recipe>(
      MaterialPageRoute<Recipe>(
        builder: (_) => RecipeFormScreen(
          controller: widget.controller,
          initialMealType: widget.mealType,
        ),
      ),
    );
    if (created != null && mounted) {
      await _selectRecipe(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color slotColor = AppTheme.mealSlotColor(
      widget.mealType,
      Theme.of(context).brightness,
    );
    final DateTime day = AppDateUtils.parseDateKey(widget.dateKey);
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final List<Recipe> filteredRecipes = widget.controller.filterRecipes(
      query: _searchQuery,
      mealType: _filterBySlotType ? widget.mealType : null,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: slotColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.mealType.icon, color: slotColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Add ${widget.mealType.label}',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AppDateUtils.formatFullDay(day),
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const <ButtonSegment<bool>>[
                  ButtonSegment<bool>(
                    value: false,
                    icon: Icon(Icons.menu_book_outlined),
                    label: Text('Recipe Library'),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    icon: Icon(Icons.flash_on_outlined),
                    label: Text('Quick Meal'),
                  ),
                ],
                selected: <bool>{_isQuickMeal},
                onSelectionChanged: (Set<bool> selection) {
                  setState(() {
                    _isQuickMeal = selection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_isQuickMeal)
                Form(
                  key: _quickFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextFormField(
                        controller: _customTitleCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Meal name',
                          hintText: 'e.g. Leftover Pasta or Avocado Toast',
                        ),
                        validator: (String? v) =>
                            Validators.requiredText(v, fieldName: 'Meal name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _customServingsCtrl,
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
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _customNotesCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText: 'Any prep notes or side dishes',
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _submitQuickMeal,
                        icon: const Icon(Icons.check),
                        label: const Text('Add to Plan'),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search recipes...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (String value) {
                        setState(() => _searchQuery = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        FilterChip(
                          label: Text('${widget.mealType.label} only'),
                          selected: _filterBySlotType,
                          onSelected: (bool selected) {
                            setState(() => _filterBySlotType = selected);
                          },
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _createRecipeAndReturn,
                          icon: const Icon(Icons.add),
                          label: const Text('New Recipe'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (filteredRecipes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: <Widget>[
                            Text(
                              widget.controller.recipes.isEmpty
                                  ? 'No recipes saved yet.'
                                  : 'No matching recipes.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () {
                                setState(() => _isQuickMeal = true);
                              },
                              child: const Text('Create Quick Meal Instead'),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredRecipes.map((Recipe recipe) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                recipe.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: <Widget>[
                                    MealTypeBadge(
                                      mealType: recipe.mealType,
                                      compact: true,
                                    ),
                                    const SizedBox(width: 8),
                                    Text('${recipe.servings} serv'),
                                  ],
                                ),
                              ),
                              trailing: Icon(
                                Icons.add_circle_outline,
                                color: scheme.primary,
                              ),
                              onTap: () => _selectRecipe(recipe),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
