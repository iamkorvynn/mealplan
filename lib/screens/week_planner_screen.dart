import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/date_utils.dart';
import '../utils/validators.dart';
import '../widgets/day_meal_slot_tile.dart';
import '../widgets/week_header_bar.dart';
import 'move_meal_sheet.dart';
import 'slot_picker_sheet.dart';

/// 7-day weekly meal planner with Breakfast/Lunch/Dinner/Snack slots per day.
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
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController titleCtrl = TextEditingController(
      text: meal.customTitle ?? '',
    );
    final TextEditingController notesCtrl = TextEditingController(
      text: meal.notes,
    );
    final TextEditingController servingsCtrl = TextEditingController(
      text: meal.servings.toString(),
    );

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            meal.isCustom
                ? 'Edit Quick Meal'
                : 'Edit ${meal.displayTitle(controller.recipesById)}',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (meal.isCustom) ...<Widget>[
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Meal name'),
                      validator: (String? v) =>
                          Validators.requiredText(v, fieldName: 'Meal name'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: servingsCtrl,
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
                    controller: notesCtrl,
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

    if (saved == true) {
      final int servings =
          int.tryParse(servingsCtrl.text.trim()) ?? meal.servings;
      await controller.updatePlannedMeal(
        meal.copyWith(
          customTitle: meal.isCustom ? titleCtrl.text.trim() : meal.customTitle,
          notes: notesCtrl.text.trim(),
          servings: servings,
        ),
      );
    }

    titleCtrl.dispose();
    notesCtrl.dispose();
    servingsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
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
              padding: const EdgeInsets.all(16),
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final DateTime day = days[index];
                final String dateKey = AppDateUtils.dateKey(day);
                final bool isToday = AppDateUtils.isSameDay(
                  day,
                  controller.today,
                );

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              AppDateUtils.formatFullDay(day),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isToday ? scheme.primary : null,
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
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Today',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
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
