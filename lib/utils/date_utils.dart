import 'package:intl/intl.dart';

/// Calendar and date-key formatting helpers using local calendar days.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _shortMonthDay = DateFormat('MMM d');
  static final DateFormat _dayHeaderFormat = DateFormat('EEE, MMM d');
  static final DateFormat _fullDayFormat = DateFormat('EEEE, MMM d');

  static const List<String> _weekdayNames = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _shortWeekdayNames = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Strips the time-of-day component using calendar year, month, and day.
  static DateTime stripTime(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Formats [date] as a stable `yyyy-MM-dd` key.
  static String dateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `yyyy-MM-dd` date key into a local [DateTime].
  static DateTime parseDateKey(String key) {
    final List<String> parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date key: $key');
    }
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);
    final int day = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  /// Computes the start of the week containing [date] given [weekStartDay] (1=Mon..7=Sun).
  static DateTime startOfWeek(
    DateTime date, {
    int weekStartDay = DateTime.monday,
  }) {
    final DateTime clean = stripTime(date);
    final int normalizedStart = weekStartDay.clamp(1, 7);
    final int diff = (clean.weekday - normalizedStart + 7) % 7;
    return DateTime(clean.year, clean.month, clean.day - diff);
  }

  /// Returns the 7 calendar days starting at [weekStart].
  static List<DateTime> weekDays(DateTime weekStart) {
    final DateTime clean = stripTime(weekStart);
    return List<DateTime>.generate(
      7,
      (int i) => DateTime(clean.year, clean.month, clean.day + i),
    );
  }

  /// Returns the 7 `yyyy-MM-dd` keys starting at [weekStart].
  static List<String> weekDateKeys(DateTime weekStart) {
    return weekDays(weekStart).map(dateKey).toList();
  }

  /// Returns the start date of the previous 7-day week.
  static DateTime previousWeek(DateTime weekStart) {
    final DateTime clean = stripTime(weekStart);
    return DateTime(clean.year, clean.month, clean.day - 7);
  }

  /// Returns the start date of the next 7-day week.
  static DateTime nextWeek(DateTime weekStart) {
    final DateTime clean = stripTime(weekStart);
    return DateTime(clean.year, clean.month, clean.day + 7);
  }

  /// Whether [a] and [b] fall on the same calendar date.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Formats a human-readable week range such as `Nov 24 – Nov 30`.
  static String formatWeekRange(DateTime weekStart) {
    final DateTime start = stripTime(weekStart);
    final DateTime end = DateTime(start.year, start.month, start.day + 6);
    if (start.month == end.month && start.year == end.year) {
      return '${_shortMonthDay.format(start)} – ${end.day}';
    }
    return '${_shortMonthDay.format(start)} – ${_shortMonthDay.format(end)}';
  }

  /// Formats a short day header such as `Fri, Nov 27`.
  static String formatDayHeader(DateTime day) {
    return _dayHeaderFormat.format(stripTime(day));
  }

  /// Formats a full day header such as `Friday, Nov 27`.
  static String formatFullDay(DateTime day) {
    return _fullDayFormat.format(stripTime(day));
  }

  /// Formats a short month-day label such as `Nov 27`.
  static String formatShortMonthDay(DateTime day) {
    return _shortMonthDay.format(stripTime(day));
  }

  /// Full weekday name for [weekday] in `1..7`.
  static String weekdayName(int weekday) {
    return _weekdayNames[(weekday - 1).clamp(0, 6)];
  }

  /// Three-letter weekday name for [weekday] in `1..7`.
  static String shortWeekdayName(int weekday) {
    return _shortWeekdayNames[(weekday - 1).clamp(0, 6)];
  }

  /// Whether [date] is strictly before [today] on the calendar.
  static bool isPastDay(DateTime date, DateTime today) {
    return stripTime(date).isBefore(stripTime(today));
  }

  /// Returns `Today`, `Tomorrow`, `Yesterday`, or the formatted day header.
  static String relativeDayLabel(DateTime date, DateTime today) {
    final DateTime cleanDate = stripTime(date);
    final DateTime cleanToday = stripTime(today);
    final int diffDays = cleanDate.difference(cleanToday).inDays;
    return switch (diffDays) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => formatDayHeader(cleanDate),
    };
  }
}
