import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/quantity_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/meal_type_badge.dart';
import 'recipe_form_screen.dart';

/// Displays full details of a saved [Recipe] in the Warm Kitchen Stitch layout,
/// with hero summary block, live serving-scaling preview, edit/delete actions,
/// favorite toggle, and weekly scheduling.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.controller,
    required this.recipeId,
  });

  final MealPlanController controller;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int? _previewServings;

  Future<void> _deleteRecipe(BuildContext context, Recipe recipe) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete Recipe',
      message:
          'Delete "${recipe.name}"? Existing planned meals will keep their name as a quick meal.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await widget.controller.deleteRecipe(recipe.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _planRecipe(
    BuildContext context,
    Recipe recipe,
    int servings,
  ) async {
    final List<DateTime> days = widget.controller.selectedWeekDays;
    String selectedDateKey = AppDateUtils.dateKey(days.first);
    MealType selectedSlot = recipe.mealType;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text('Schedule "${recipe.name}"'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('Day'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: days.map((DateTime day) {
                        final String key = AppDateUtils.dateKey(day);
                        return ChoiceChip(
                          label: Text(AppDateUtils.formatDayHeader(day)),
                          selected: selectedDateKey == key,
                          onSelected: (_) =>
                              setDialogState(() => selectedDateKey = key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text('Meal slot'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: MealType.values.map((MealType type) {
                        return ChoiceChip(
                          label: Text(type.label),
                          selected: selectedSlot == type,
                          onSelected: (_) =>
                              setDialogState(() => selectedSlot = type),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Add to Plan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      await widget.controller.addPlannedMeal(
        dateKey: selectedDateKey,
        mealType: selectedSlot,
        recipeId: recipe.id,
        servings: servings,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Added "${recipe.name}" to plan')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final Recipe? recipe = widget.controller.recipesById[widget.recipeId];
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: const Center(child: Text('Recipe not found.')),
          );
        }

        final int activeServings = _previewServings ?? recipe.servings;
        final List<Ingredient> scaledIngredients = recipe.scaledIngredients(
          activeServings,
        );
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final Brightness brightness = Theme.of(context).brightness;
        final Color slotColor = AppTheme.mealSlotColor(
          recipe.mealType,
          brightness,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(
              recipe.name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: recipe.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                icon: Icon(
                  recipe.isFavorite ? Icons.star : Icons.star_border,
                  color: recipe.isFavorite ? scheme.tertiary : null,
                ),
                onPressed: () =>
                    widget.controller.toggleRecipeFavorite(recipe),
              ),
              IconButton(
                tooltip: 'Edit recipe',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecipeFormScreen(
                        controller: widget.controller,
                        existingRecipe: recipe,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete recipe',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteRecipe(context, recipe),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Warm Kitchen hero visual block + metadata chips
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        slotColor.withValues(alpha: 0.2),
                        scheme.primaryContainer.withValues(alpha: 0.25),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: slotColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.88),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          recipe.mealType.icon,
                          size: 32,
                          color: slotColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          MealTypeBadge(mealType: recipe.mealType),
                          Chip(
                            avatar: const Icon(Icons.people_outline, size: 16),
                            label: Text('${recipe.servings} servings'),
                          ),
                          if (recipe.prepTimeMinutes != null)
                            Chip(
                              avatar: const Icon(
                                Icons.timer_outlined,
                                size: 16,
                              ),
                              label: Text('${recipe.prepTimeMinutes} min prep'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.tune, size: 18, color: scheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            activeServings == recipe.servings
                                ? 'Scale ingredients ($activeServings serv)'
                                : 'Scaled preview ($activeServings serv)',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fewer servings',
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: activeServings > AppConstants.minServings
                              ? () => setState(() {
                                    final int current =
                                        _previewServings ?? recipe.servings;
                                    _previewServings = (current - 1).clamp(
                                      AppConstants.minServings,
                                      AppConstants.maxServings,
                                    );
                                  })
                              : null,
                        ),
                        Text(
                          '$activeServings',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          tooltip: 'More servings',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: activeServings < AppConstants.maxServings
                              ? () => setState(() {
                                    final int current =
                                        _previewServings ?? recipe.servings;
                                    _previewServings = (current + 1).clamp(
                                      AppConstants.minServings,
                                      AppConstants.maxServings,
                                    );
                                  })
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () =>
                      _planRecipe(context, recipe, activeServings),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: const Text('Plan This Recipe'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Text(
                      'Ingredients (${scaledIngredients.length})',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (scaledIngredients.isEmpty)
                  Text(
                    'No ingredients listed.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: List<Widget>.generate(
                        scaledIngredients.length,
                        (int index) {
                          final Ingredient ing = scaledIngredients[index];
                          return Column(
                            children: <Widget>[
                              if (index > 0) const Divider(height: 1),
                              ListTile(
                                title: Text(
                                  ing.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: CategoryChip(category: ing.category),
                                  ),
                                ),
                                trailing: Text(
                                  QuantityFormatter.formatWithUnit(
                                    ing.quantity,
                                    ing.unit,
                                  ),
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                if (recipe.notes.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  Text(
                    'Notes',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer.withValues(
                                alpha: 0.6,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.menu_book_outlined,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              recipe.notes,
                              style: textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
