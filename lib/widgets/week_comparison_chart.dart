import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/plan_stats.dart';

/// Displays a clean bar chart comparing planned meal counts across recent weeks.
class WeekComparisonChart extends StatelessWidget {
  const WeekComparisonChart({
    super.key,
    required this.weeklyTrend,
    required this.selectedWeekStartKey,
  });

  final List<WeeklyMealCount> weeklyTrend;
  final String selectedWeekStartKey;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (weeklyTrend.isEmpty) {
      return const SizedBox.shrink();
    }

    final int maxCount = weeklyTrend.fold<int>(
      1,
      (int maxVal, WeeklyMealCount item) => math.max(maxVal, item.mealCount),
    );

    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weeklyTrend.map((WeeklyMealCount week) {
          final bool isSelected = week.weekStartKey == selectedWeekStartKey;
          final double barRatio = week.mealCount / maxCount;
          final double barHeight = week.mealCount == 0
              ? 4
              : math.max(14, barRatio * 104);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${week.mealCount}',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: barHeight,
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 32),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? scheme.primary
                          : scheme.secondaryContainer,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                        bottom: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    week.weekLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
