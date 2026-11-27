import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/date_utils.dart';

void main() {
  group('AppDateUtils relative day helpers', () {
    final DateTime today = DateTime(2026, 11, 27, 14, 30);

    test('isPastDay compares calendar days ignoring time of day', () {
      expect(
        AppDateUtils.isPastDay(DateTime(2026, 11, 26, 23, 59), today),
        isTrue,
      );
      expect(
        AppDateUtils.isPastDay(DateTime(2026, 11, 27, 0, 1), today),
        isFalse,
      );
      expect(
        AppDateUtils.isPastDay(DateTime(2026, 11, 28, 8, 0), today),
        isFalse,
      );
    });

    test('relativeDayLabel returns Today, Tomorrow, Yesterday, or formatted header', () {
      expect(
        AppDateUtils.relativeDayLabel(DateTime(2026, 11, 27), today),
        'Today',
      );
      expect(
        AppDateUtils.relativeDayLabel(DateTime(2026, 11, 28), today),
        'Tomorrow',
      );
      expect(
        AppDateUtils.relativeDayLabel(DateTime(2026, 11, 26), today),
        'Yesterday',
      );
      expect(
        AppDateUtils.relativeDayLabel(DateTime(2026, 11, 30), today),
        'Mon, Nov 30',
      );
    });
  });
}
