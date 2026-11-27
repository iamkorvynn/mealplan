import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/date_utils.dart';

void main() {
  group('AppDateUtils edge cases', () {
    test('handles leap year Feb 29 and week transitions across February', () {
      final DateTime feb26 = DateTime(2024, 2, 26); // Monday of leap week
      final List<String> keys = AppDateUtils.weekDateKeys(feb26);
      expect(keys, contains('2024-02-29'));
      expect(keys.last, '2024-03-03');
      expect(AppDateUtils.nextWeek(feb26), DateTime(2024, 3, 4));
    });

    test('handles non-leap year Feb 28 transition to March 1', () {
      final DateTime feb23 = DateTime(2026, 2, 23);
      final List<String> keys = AppDateUtils.weekDateKeys(feb23);
      expect(keys, isNot(contains('2026-02-29')));
      expect(keys.last, '2026-03-01');
    });

    test('startOfWeek works for every weekday 1..7', () {
      final DateTime sample = DateTime(2026, 11, 27); // Friday
      for (int startDay = 1; startDay <= 7; startDay++) {
        final DateTime start = AppDateUtils.startOfWeek(
          sample,
          weekStartDay: startDay,
        );
        expect(start.weekday, startDay);
        final List<DateTime> days = AppDateUtils.weekDays(start);
        expect(
          days.any((DateTime d) => AppDateUtils.isSameDay(d, sample)),
          isTrue,
        );
      }
    });

    test('formatDayHeader and formatFullDay produce expected strings', () {
      final DateTime dt = DateTime(2026, 11, 27);
      expect(AppDateUtils.formatDayHeader(dt), 'Fri, Nov 27');
      expect(AppDateUtils.formatFullDay(dt), 'Friday, Nov 27');
      expect(AppDateUtils.formatShortMonthDay(dt), 'Nov 27');
    });
  });
}
