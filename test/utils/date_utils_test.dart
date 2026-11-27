import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/date_utils.dart';

void main() {
  group('AppDateUtils', () {
    test('stripTime zeroes out hours, minutes, and seconds', () {
      final DateTime dt = DateTime(2026, 11, 27, 23, 59, 45);
      expect(AppDateUtils.stripTime(dt), DateTime(2026, 11, 27));
    });

    test('dateKey pads year, month, and day with zeroes', () {
      expect(AppDateUtils.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(AppDateUtils.dateKey(DateTime(2026, 11, 27)), '2026-11-27');
    });

    test('parseDateKey parses valid keys and throws on malformed input', () {
      expect(AppDateUtils.parseDateKey('2026-11-27'), DateTime(2026, 11, 27));
      expect(
        () => AppDateUtils.parseDateKey('2026/11/27'),
        throwsFormatException,
      );
      expect(() => AppDateUtils.parseDateKey('bad'), throwsFormatException);
    });

    test('startOfWeek handles Monday start for mid-week and Sunday dates', () {
      // 2026-11-27 is Friday
      final DateTime friday = DateTime(2026, 11, 27);
      expect(
        AppDateUtils.startOfWeek(friday, weekStartDay: DateTime.monday),
        DateTime(2026, 11, 23),
      );
      // 2026-11-29 is Sunday
      final DateTime sunday = DateTime(2026, 11, 29);
      expect(
        AppDateUtils.startOfWeek(sunday, weekStartDay: DateTime.monday),
        DateTime(2026, 11, 23),
      );
    });

    test('startOfWeek handles Sunday and Saturday weekStartDay', () {
      final DateTime friday = DateTime(2026, 11, 27);
      expect(
        AppDateUtils.startOfWeek(friday, weekStartDay: DateTime.sunday),
        DateTime(2026, 11, 22),
      );
      expect(
        AppDateUtils.startOfWeek(friday, weekStartDay: DateTime.saturday),
        DateTime(2026, 11, 21),
      );
    });

    test('weekDays and weekDateKeys return 7 consecutive days', () {
      final DateTime start = DateTime(2026, 11, 23);
      final List<DateTime> days = AppDateUtils.weekDays(start);
      final List<String> keys = AppDateUtils.weekDateKeys(start);
      expect(days.length, 7);
      expect(days.first, DateTime(2026, 11, 23));
      expect(days.last, DateTime(2026, 11, 29));
      expect(keys.first, '2026-11-23');
      expect(keys.last, '2026-11-29');
    });

    test('previousWeek and nextWeek shift by exactly 7 days across months/years', () {
      final DateTime dec28 = DateTime(2026, 12, 28);
      expect(AppDateUtils.nextWeek(dec28), DateTime(2027, 1, 4));
      expect(AppDateUtils.previousWeek(DateTime(2027, 1, 4)), dec28);
    });

    test('isSameDay ignores time-of-day differences', () {
      expect(
        AppDateUtils.isSameDay(
          DateTime(2026, 11, 27, 1, 0),
          DateTime(2026, 11, 27, 23, 59),
        ),
        isTrue,
      );
      expect(
        AppDateUtils.isSameDay(
          DateTime(2026, 11, 27),
          DateTime(2026, 11, 28),
        ),
        isFalse,
      );
    });

    test('formatWeekRange formats same-month and cross-month ranges', () {
      expect(
        AppDateUtils.formatWeekRange(DateTime(2026, 11, 23)),
        'Nov 23 – 29',
      );
      expect(
        AppDateUtils.formatWeekRange(DateTime(2026, 11, 30)),
        'Nov 30 – Dec 6',
      );
    });

    test('weekdayName and shortWeekdayName map 1..7 and clamp extremes', () {
      expect(AppDateUtils.weekdayName(1), 'Monday');
      expect(AppDateUtils.weekdayName(7), 'Sunday');
      expect(AppDateUtils.shortWeekdayName(5), 'Fri');
      expect(AppDateUtils.weekdayName(0), 'Monday');
      expect(AppDateUtils.weekdayName(9), 'Sunday');
    });
  });
}
