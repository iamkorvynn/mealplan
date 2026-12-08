import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/plan_stats.dart';
import '../theme/app_theme.dart';

/// Displays a pill-track bar chart comparing planned meal counts across recent weeks
/// in Warm Kitchen basil green and saffron amber.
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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (weeklyTrend.isEmpty) {
      return const SizedBox.shrink();
    }

    final int maxCount = weeklyTrend.fold<int>(
      1,
      (int maxVal, WeeklyMealCount item) => math.max(maxVal, item.mealCount),
    );

    final Color secondaryBarColor =
        isDark ? const Color(0xFFF3C669) : AppTheme.saffronAmber;

    return SizedBox(
      height: 172,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weeklyTrend.map((WeeklyMealCount week) {
          final bool isSelected = week.weekStartKey == selectedWeekStartKey;
          final double barRatio = week.mealCount / maxCount;
          final double barHeight =
              week.mealCount == 0 ? 6 : math.max(16, barRatio * 104);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${week.mealCount}',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 108,
                    width: 24,
                    alignment: Alignment.bottomCenter,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      height: barHeight,
                      width: 24,
                      decoration: BoxDecoration(
                        color: isSelected ? scheme.primary : secondaryBarColor,
                        borderRadius: BorderRadius.circular(12),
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
                          isSelected ? FontWeight.w700 : FontWeight.w500,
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
