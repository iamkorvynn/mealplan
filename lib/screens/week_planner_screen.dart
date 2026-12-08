import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/day_meal_slot_tile.dart';
import '../widgets/week_header_bar.dart';
import 'move_meal_sheet.dart';
import 'slot_picker_sheet.dart';

/// 7-day weekly meal planner with basil-green day headers, planned counters,
/// and scannable Breakfast/Lunch/Dinner/Snack slot cards.
class WeekPlannerScreen extends StatelessWidget {
  const WeekPlannerScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  Future<void> _editPlannedMeal(
    BuildContext context,
    PlannedMeal meal,
  ) async {
    final ({String title, String notes, int servings})? result =
        await showDialog<({String title, String notes, int servings})>(
      context: context,
      builder: (_) => _EditPlannedMealDialog(
        meal: meal,
        displayTitle: meal.displayTitle(controller.recipesById),
      ),
    );

    if (result != null) {
      await controller.updatePlannedMeal(
        meal.copyWith(
          customTitle: meal.isCustom ? result.title : meal.customTitle,
          notes: result.notes,
          servings: result.servings,
        ),
      );
    }
  }

  Future<void> _copyPreviousWeek(BuildContext context) async {
    final DateTime prevWeek = AppDateUtils.previousWeek(
      controller.selectedWeekStart,
    );
    final int copied = await controller.copyWeekPlan(
      sourceWeekStart: prevWeek,
      targetWeekStart: controller.selectedWeekStart,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              copied == 0
                  ? 'No new meals to copy from previous week'
                  : 'Copied $copied meal${copied == 1 ? '' : 's'} from previous week',
            ),
          ),
        );
    }
  }

  Future<void> _clearThisWeek(BuildContext context) async {
    if (controller.selectedWeekMeals.isEmpty) return;
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Clear Week Plan',
      message: 'Remove all planned meals for this week?',
      confirmLabel: 'Clear Week',
      isDestructive: true,
    );
    if (confirmed) {
      await controller.clearWeekPlan(controller.selectedWeekStart);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<DateTime> days = controller.selectedWeekDays;
    final Map<String, Recipe> recipesById = controller.recipesById;

    return Column(
      children: <Widget>[
        WeekHeaderBar(
          weekStart: controller.selectedWeekStart,
          isThisWeek: controller.isViewingThisWeek,
          onPreviousWeek: controller.goToPreviousWeek,
          onNextWeek: controller.goToNextWeek,
          onJumpToThisWeek: controller.goToThisWeek,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () => _copyPreviousWeek(context),
                icon: const Icon(Icons.copy_all_outlined, size: 17),
                label: const Text('Copy Last Week'),
              ),
              const Spacer(),
              if (controller.selectedWeekMeals.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _clearThisWeek(context),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                  label: const Text('Clear Week'),
                ),
            ],
          ),
        ),
        Expanded(
          child: GestureDetector(
            onHorizontalDragEnd: (DragEndDetails details) {
              final double velocity = details.primaryVelocity ?? 0;
              if (velocity < -300) {
                controller.goToNextWeek();
              } else if (velocity > 300) {
                controller.goToPreviousWeek();
              }
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final DateTime day = days[index];
                final String dateKey = AppDateUtils.dateKey(day);
                final bool isToday = AppDateUtils.isSameDay(
                  day,
                  controller.today,
                );
                final int plannedCount = MealType.values
                    .where(
                      (MealType t) => controller.mealForSlot(dateKey, t) != null,
                    )
                    .length;

                final Color headerBg = isDark
                    ? scheme.primaryContainer
                    : AppTheme.basilGreen;
                final Color headerFg =
                    isDark ? scheme.onPrimaryContainer : Colors.white;

                return Card(
                  color: isToday
                      ? scheme.primaryContainer.withValues(alpha: 0.14)
                      : null,
                  shape: isToday
                      ? RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: scheme.primary.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                        )
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: headerBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        AppDateUtils.formatFullDay(day),
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: headerFg,
                                        ),
                                      ),
                                    ),
                                    if (isToday) ...<Widget>[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? scheme.secondary
                                              : AppTheme.citrusOrange,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          'Today',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: isDark
                                                ? scheme.onSecondary
                                                : Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                '$plannedCount/${MealType.values.length} planned',
                                style: textTheme.labelSmall?.copyWith(
                                  color: headerFg.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...MealType.values.map((MealType type) {
                          final PlannedMeal? meal = controller.mealForSlot(
                            dateKey,
                            type,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: DayMealSlotTile(
                              mealType: type,
                              meal: meal,
                              recipesById: recipesById,
                              onAdd: () => showSlotPickerSheet(
                                context,
                                controller: controller,
                                dateKey: dateKey,
                                mealType: type,
                              ),
                              onEdit: () {
                                if (meal != null) {
                                  _editPlannedMeal(context, meal);
                                }
                              },
                              onMove: () {
                                if (meal != null) {
                                  showMoveMealSheet(
                                    context,
                                    controller: controller,
                                    meal: meal,
                                  );
                                }
                              },
                              onSaveAsRecipe: meal != null && meal.isCustom
                                  ? () async {
                                      final Recipe? created = await controller
                                          .saveCustomMealAsRecipe(meal);
                                      if (created != null && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Saved "${created.name}" to Recipes',
                                              ),
                                            ),
                                          );
                                      }
                                    }
                                  : null,
                              onDelete: () {
                                if (meal != null) {
                                  controller.deletePlannedMeal(meal);
                                }
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EditPlannedMealDialog extends StatefulWidget {
  const _EditPlannedMealDialog({
    required this.meal,
    required this.displayTitle,
  });

  final PlannedMeal meal;
  final String displayTitle;

  @override
  State<_EditPlannedMealDialog> createState() => _EditPlannedMealDialogState();
}

class _EditPlannedMealDialogState extends State<_EditPlannedMealDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _servingsCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.meal.customTitle ?? '');
    _notesCtrl = TextEditingController(text: widget.meal.notes);
    _servingsCtrl = TextEditingController(
      text: widget.meal.servings.toString(),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _servingsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.meal.isCustom
            ? 'Edit Quick Meal'
            : 'Edit ${widget.displayTitle}',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.meal.isCustom) ...<Widget>[
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Meal name'),
                  validator: (String? v) =>
                      Validators.requiredText(v, fieldName: 'Meal name'),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _servingsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Servings'),
                validator: (String? v) => Validators.positiveInt(
                  v,
                  fieldName: 'Servings',
                  min: AppConstants.minServings,
                  max: AppConstants.maxServings,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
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
              final int servings =
                  int.tryParse(_servingsCtrl.text.trim()) ??
                  widget.meal.servings;
              Navigator.of(context).pop((
                title: _titleCtrl.text.trim(),
                notes: _notesCtrl.text.trim(),
                servings: servings,
              ));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
