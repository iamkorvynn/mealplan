import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/date_utils.dart';

void main() {
  group('AppDateUtils calendar matrix', () {
    const Map<int, String> expectedNames = <int, String>{
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };

    for (final MapEntry<int, String> entry in expectedNames.entries) {
      test('weekdayName(${entry.key}) returns ${entry.value}', () {
        expect(AppDateUtils.weekdayName(entry.key), entry.value);
        expect(
          AppDateUtils.shortWeekdayName(entry.key),
          entry.value.substring(0, 3),
        );
      });
    }

    test('dateKey and parseDateKey invert across century dates', () {
      final List<DateTime> dates = <DateTime>[
        DateTime(2025, 1, 1),
        DateTime(2026, 2, 28),
        DateTime(2026, 11, 27),
        DateTime(2026, 12, 31),
        DateTime(2028, 2, 29),
      ];
      for (final DateTime dt in dates) {
        final String key = AppDateUtils.dateKey(dt);
        expect(AppDateUtils.parseDateKey(key), dt);
      }
    });

    test('weekDays always yields ascending consecutive dates', () {
      final List<DateTime> days = AppDateUtils.weekDays(DateTime(2026, 11, 29));
      expect(days.length, 7);
      for (int i = 1; i < days.length; i++) {
        expect(days[i].difference(days[i - 1]).inDays, 1);
      }
    });

    test('previousWeek followed by nextWeek is identity', () {
      final DateTime start = DateTime(2026, 11, 23);
      expect(AppDateUtils.nextWeek(AppDateUtils.previousWeek(start)), start);
    });

    test('formatWeekRange omits repeated month name within same month', () {
      expect(AppDateUtils.formatWeekRange(DateTime(2026, 11, 2)), 'Nov 2 – 8');
    });

    test('parseDateKey throws FormatException on invalid segment count', () {
      expect(() => AppDateUtils.parseDateKey('2026-11'), throwsFormatException);
    });
  });
}
