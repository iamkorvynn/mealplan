import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/date_utils.dart';

/// Opens a bottom sheet to move [meal] to another day or [MealType] slot.
Future<void> showMoveMealSheet(
  BuildContext context, {
  required MealPlanController controller,
  required PlannedMeal meal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return _MoveMealSheetBody(controller: controller, meal: meal);
    },
  );
}

class _MoveMealSheetBody extends StatefulWidget {
  const _MoveMealSheetBody({
    required this.controller,
    required this.meal,
  });

  final MealPlanController controller;
  final PlannedMeal meal;

  @override
  State<_MoveMealSheetBody> createState() => _MoveMealSheetBodyState();
}

class _MoveMealSheetBodyState extends State<_MoveMealSheetBody> {
  late String _targetDateKey;
  late MealType _targetMealType;

  @override
  void initState() {
    super.initState();
    _targetDateKey = widget.meal.dateKey;
    _targetMealType = widget.meal.mealType;
  }

  Future<void> _confirmMove() async {
    await widget.controller.movePlannedMeal(
      meal: widget.meal,
      targetDateKey: _targetDateKey,
      targetMealType: _targetMealType,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<DateTime> days = widget.controller.selectedWeekDays;
    final PlannedMeal? occupant = widget.controller.mealForSlot(
      _targetDateKey,
      _targetMealType,
    );
    final bool isSameSlot =
        _targetDateKey == widget.meal.dateKey &&
        _targetMealType == widget.meal.mealType;
    final bool willSwap = occupant != null && occupant.id != widget.meal.id;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Move "${widget.meal.displayTitle(widget.controller.recipesById)}"',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Select day',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: days.map((DateTime day) {
                          final String key = AppDateUtils.dateKey(day);
                          return ChoiceChip(
                            label: Text(AppDateUtils.formatDayHeader(day)),
                            selected: _targetDateKey == key,
                            onSelected: (_) =>
                                setState(() => _targetDateKey = key),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select slot',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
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
                            selected: _targetMealType == type,
                            onSelected: (_) =>
                                setState(() => _targetMealType = type),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              if (willSwap) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Slot already has "${occupant.displayTitle(widget.controller.recipesById)}". Moving here will swap them.',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: isSameSlot ? null : _confirmMove,
                icon: const Icon(Icons.drive_file_move_outlined),
                label: Text(willSwap ? 'Swap Meals' : 'Move Meal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
