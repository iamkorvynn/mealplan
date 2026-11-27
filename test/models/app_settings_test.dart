import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults match expected initial configuration', () {
      const AppSettings settings = AppSettings.defaults();
      expect(settings.weekStartDay, DateTime.monday);
      expect(settings.defaultServings, 2);
      expect(settings.themeMode, AppThemeMode.system);
      expect(settings.notificationsEnabled, isFalse);
      expect(settings.reminderHour, 18);
      expect(settings.reminderMinute, 0);
    });

    test('toStringMap and fromStringMap roundtrip preserves all settings', () {
      const AppSettings original = AppSettings(
        weekStartDay: DateTime.sunday,
        defaultServings: 4,
        themeMode: AppThemeMode.dark,
        notificationsEnabled: true,
        reminderHour: 7,
        reminderMinute: 45,
      );
      final AppSettings restored = AppSettings.fromStringMap(
        original.toStringMap(),
      );
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('fromStringMap clamps out-of-range numeric settings', () {
      final AppSettings clamped = AppSettings.fromStringMap(<String, String>{
        'week_start_day': '99',
        'default_servings': '-5',
        'theme_mode': 'invalid',
        'notifications_enabled': '0',
        'reminder_hour': '30',
        'reminder_minute': '-10',
      });
      expect(clamped.weekStartDay, 7);
      expect(clamped.defaultServings, 1);
      expect(clamped.themeMode, AppThemeMode.system);
      expect(clamped.notificationsEnabled, isFalse);
      expect(clamped.reminderHour, 23);
      expect(clamped.reminderMinute, 0);
    });

    test('AppThemeMode maps to Material ThemeMode correctly', () {
      expect(AppThemeMode.system.materialMode, ThemeMode.system);
      expect(AppThemeMode.light.materialMode, ThemeMode.light);
      expect(AppThemeMode.dark.materialMode, ThemeMode.dark);
    });
  });
}
