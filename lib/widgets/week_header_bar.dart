import 'package:material_ui/material_ui.dart';

import '../utils/date_utils.dart';

/// Week navigation bar showing current date range, prev/next buttons, and "This week" jump.
class WeekHeaderBar extends StatelessWidget {
  const WeekHeaderBar({
    super.key,
    required this.weekStart,
    required this.isThisWeek,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onJumpToThisWeek,
  });

  final DateTime weekStart;
  final bool isThisWeek;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onJumpToThisWeek;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Previous week',
            onPressed: onPreviousWeek,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppDateUtils.formatWeekRange(weekStart),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isThisWeek)
                  Text(
                    'This week',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (!isThisWeek)
            TextButton.icon(
              onPressed: onJumpToThisWeek,
              icon: const Icon(Icons.today, size: 16),
              label: const Text('This week'),
            ),
          IconButton(
            tooltip: 'Next week',
            onPressed: onNextWeek,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
