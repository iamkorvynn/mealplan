import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/app_settings.dart';

void main() {
  group('AppSettings edge cases', () {
    test('fromStringMap falls back to defaults on non-numeric strings', () {
      final AppSettings settings = AppSettings.fromStringMap(<String, String>{
        'week_start_day': 'monday',
        'default_servings': 'two',
        'theme_mode': 'light',
        'notifications_enabled': '1',
        'reminder_hour': 'noon',
        'reminder_minute': 'half',
      });
      expect(settings.weekStartDay, DateTime.monday);
      expect(settings.defaultServings, 2);
      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.notificationsEnabled, isTrue);
      expect(settings.reminderHour, 18);
      expect(settings.reminderMinute, 0);
    });

    test('clamps servings upper bound to 24 and hour/minute upper bounds', () {
      final AppSettings settings = AppSettings.fromStringMap(<String, String>{
        'default_servings': '100',
        'reminder_hour': '99',
        'reminder_minute': '99',
      });
      expect(settings.defaultServings, 24);
      expect(settings.reminderHour, 23);
      expect(settings.reminderMinute, 59);
    });

    test('copyWith updates individual preferences without side effects', () {
      const AppSettings base = AppSettings.defaults();
      final AppSettings updated = base.copyWith(
        weekStartDay: DateTime.wednesday,
        reminderMinute: 30,
      );
      expect(updated.weekStartDay, DateTime.wednesday);
      expect(updated.reminderMinute, 30);
      expect(updated.defaultServings, base.defaultServings);
      expect(updated.themeMode, base.themeMode);
    });
  });
}
