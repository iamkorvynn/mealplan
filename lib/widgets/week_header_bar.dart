import 'package:material_ui/material_ui.dart';

import '../utils/date_utils.dart';

/// Floating Warm Kitchen week navigation bar showing current date range,
/// prev/next buttons, swipe indicator dots, and "This week" jump.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: <Widget>[
                        Text(
                          AppDateUtils.formatWeekRange(weekStart),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isThisWeek)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'This week',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _Dot(color: scheme.outlineVariant, width: 6),
                        const SizedBox(width: 4),
                        _Dot(color: scheme.primary, width: 16),
                        const SizedBox(width: 4),
                        _Dot(color: scheme.outlineVariant, width: 6),
                      ],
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
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
