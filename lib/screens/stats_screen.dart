import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/completion_ring.dart';
import '../widgets/meal_type_badge.dart';
import '../widgets/week_comparison_chart.dart';
import '../widgets/week_header_bar.dart';

/// Statistics screen displaying weekly slot completion, distinct ingredients,
/// most-cooked recipes, and week-over-week meal counts in the Warm Kitchen layout.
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
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final PlanStats stats = controller.currentWeekStats;
    final int percent = (stats.completionRatio * 100).round();
    final Color saffronColor =
        isDark ? const Color(0xFFF3C669) : AppTheme.saffronAmber;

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
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Cooking Stats',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: stats.completionRatio >= 0.5
                            ? scheme.primaryContainer
                            : scheme.tertiaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        stats.completionRatio >= 0.5 ? 'On Track' : 'In Progress',
                        style: textTheme.labelSmall?.copyWith(
                          color: stats.completionRatio >= 0.5
                              ? scheme.onPrimaryContainer
                              : scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Weekly overview card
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
                                  fontWeight: FontWeight.w800,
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
                const SizedBox(height: 14),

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
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (stats.weekOverWeekDelta != 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: stats.weekOverWeekDelta > 0
                                      ? scheme.primaryContainer
                                      : scheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(20),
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
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Planned meals across the last 6 weeks',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            _LegendDot(
                              color: scheme.primary,
                              label: 'Current',
                            ),
                            const SizedBox(width: 10),
                            _LegendDot(
                              color: saffronColor,
                              label: 'Prior',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        WeekComparisonChart(
                          weeklyTrend: stats.weeklyTrend,
                          selectedWeekStartKey: stats.weekStartKey,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Most-cooked recipes
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              'Most-Cooked Recipes',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            if (stats.mostCookedRecipes.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.tertiaryContainer.withValues(
                                    alpha: 0.7,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Top ${stats.mostCookedRecipes.take(8).length}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onTertiaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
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
                            final Color slotColor = AppTheme.mealSlotColor(
                              usage.mealType,
                              brightness,
                            );
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: slotColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  usage.mealType.icon,
                                  size: 20,
                                  color: slotColor,
                                ),
                              ),
                              title: Text(
                                usage.recipeName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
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
                              trailing: Container(
                                constraints: const BoxConstraints(minWidth: 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${usage.count}',
                                  textAlign: TextAlign.center,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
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
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
