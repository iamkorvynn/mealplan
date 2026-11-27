import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/core/constants.dart';

void main() {
  group('AppConstants', () {
    test('weekly grid constants are consistent', () {
      expect(AppConstants.daysPerWeek, 7);
      expect(AppConstants.slotsPerDay, 4);
      expect(
        AppConstants.totalSlotsPerWeek,
        AppConstants.daysPerWeek * AppConstants.slotsPerDay,
      );
    });

    test('servings bounds and defaults are valid', () {
      expect(AppConstants.minServings, 1);
      expect(
        AppConstants.defaultServings,
        inInclusiveRange(AppConstants.minServings, AppConstants.maxServings),
      );
      expect(AppConstants.defaultReminderHour, inInclusiveRange(0, 23));
      expect(AppConstants.defaultReminderMinute, inInclusiveRange(0, 59));
    });

    test('commonUnits contains unique non-empty unit labels', () {
      expect(AppConstants.commonUnits, isNotEmpty);
      expect(
        AppConstants.commonUnits.toSet().length,
        AppConstants.commonUnits.length,
      );
      for (final String unit in AppConstants.commonUnits) {
        expect(unit.trim(), isNotEmpty);
      }
    });

    test('database metadata is initialized', () {
      expect(AppConstants.databaseName, 'mealplan.db');
      expect(AppConstants.databaseVersion, greaterThanOrEqualTo(1));
    });
  });
}
