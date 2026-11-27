import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../widgets/completion_ring.dart';
import '../widgets/meal_type_badge.dart';
import '../widgets/week_comparison_chart.dart';
import '../widgets/week_header_bar.dart';

/// Statistics screen displaying weekly slot completion, distinct ingredients,
/// most-cooked recipes, and week-over-week meal counts.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final PlanStats stats = controller.currentWeekStats;
    final int percent = (stats.completionRatio * 100).round();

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        CompletionRing(
                          progress: stats.completionRatio,
                          centerTitle: '$percent%',
                          centerSubtitle:
                              '${stats.slotsFilledThisWeek}/${stats.totalSlotsThisWeek}',
                          size: 104,
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Weekly Overview',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _StatLine(
                                label: 'Meals planned',
                                value: '${stats.mealsPlannedThisWeek}',
                              ),
                              const SizedBox(height: 4),
                              _StatLine(
                                label: 'Slots filled',
                                value:
                                    '${stats.slotsFilledThisWeek} / ${stats.totalSlotsThisWeek}',
                              ),
                              const SizedBox(height: 4),
                              _StatLine(
                                label: 'Distinct ingredients',
                                value: '${stats.distinctIngredientsThisWeek}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Week-over-week comparison
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Week-over-Week Meals',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (stats.weekOverWeekDelta != 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: stats.weekOverWeekDelta > 0
                                      ? scheme.primaryContainer
                                      : scheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  stats.weekOverWeekDelta > 0
                                      ? '+${stats.weekOverWeekDelta} vs last wk'
                                      : '${stats.weekOverWeekDelta} vs last wk',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: stats.weekOverWeekDelta > 0
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Planned meals across the last 6 weeks',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        WeekComparisonChart(
                          weeklyTrend: stats.weeklyTrend,
                          selectedWeekStartKey: stats.weekStartKey,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Most-cooked recipes
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Most-Cooked Recipes',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (stats.mostCookedRecipes.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Plan saved recipes to see your most-cooked favorites here.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        else
                          ...stats.mostCookedRecipes.take(8).map((
                            RecipeUsageStat usage,
                          ) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                usage.recipeName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: MealTypeBadge(
                                    mealType: usage.mealType,
                                    compact: true,
                                  ),
                                ),
                              ),
                              trailing: CircleAvatar(
                                radius: 16,
                                backgroundColor: scheme.primaryContainer,
                                child: Text(
                                  '${usage.count}',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const Spacer(),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
