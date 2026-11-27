import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Theme preference options persisted in local settings.
enum AppThemeMode {
  system('system', 'System', ThemeMode.system),
  light('light', 'Light', ThemeMode.light),
  dark('dark', 'Dark', ThemeMode.dark);

  const AppThemeMode(this.key, this.label, this.materialMode);

  final String key;
  final String label;
  final ThemeMode materialMode;

  /// Parses a string key into an [AppThemeMode].
  static AppThemeMode fromKey(String key) {
    for (final AppThemeMode mode in AppThemeMode.values) {
      if (mode.key == key) return mode;
    }
    return AppThemeMode.system;
  }
}

/// User-configurable local preferences for MealPlan.
class AppSettings {
  const AppSettings({
    this.weekStartDay = AppConstants.defaultWeekStartDay,
    this.defaultServings = AppConstants.defaultServings,
    this.themeMode = AppThemeMode.system,
    this.notificationsEnabled = false,
    this.reminderHour = AppConstants.defaultReminderHour,
    this.reminderMinute = AppConstants.defaultReminderMinute,
  });

  /// Creates settings initialized to application defaults.
  const AppSettings.defaults() : this();

  /// Weekday integer (1 = Monday .. 7 = Sunday) matching Dart's [DateTime.weekday].
  final int weekStartDay;
  final int defaultServings;
  final AppThemeMode themeMode;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  /// Returns a copy with selectively updated settings.
  AppSettings copyWith({
    int? weekStartDay,
    int? defaultServings,
    AppThemeMode? themeMode,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      weekStartDay: weekStartDay ?? this.weekStartDay,
      defaultServings: defaultServings ?? this.defaultServings,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  /// Serializes settings into a key-value map for local storage.
  Map<String, String> toStringMap() {
    return <String, String>{
      'week_start_day': weekStartDay.toString(),
      'default_servings': defaultServings.toString(),
      'theme_mode': themeMode.key,
      'notifications_enabled': notificationsEnabled ? '1' : '0',
      'reminder_hour': reminderHour.toString(),
      'reminder_minute': reminderMinute.toString(),
    };
  }

  /// Deserializes [AppSettings] from persisted key-value pairs.
  factory AppSettings.fromStringMap(Map<String, String> map) {
    final int parsedWeekStart =
        int.tryParse(map['week_start_day'] ?? '') ??
        AppConstants.defaultWeekStartDay;
    final int clampedWeekStart = parsedWeekStart.clamp(1, 7);

    final int parsedServings =
        int.tryParse(map['default_servings'] ?? '') ??
        AppConstants.defaultServings;
    final int clampedServings = parsedServings.clamp(
      AppConstants.minServings,
      AppConstants.maxServings,
    );

    final int parsedHour =
        int.tryParse(map['reminder_hour'] ?? '') ??
        AppConstants.defaultReminderHour;
    final int parsedMinute =
        int.tryParse(map['reminder_minute'] ?? '') ??
        AppConstants.defaultReminderMinute;

    return AppSettings(
      weekStartDay: clampedWeekStart,
      defaultServings: clampedServings,
      themeMode: AppThemeMode.fromKey(map['theme_mode'] ?? 'system'),
      notificationsEnabled: map['notifications_enabled'] == '1',
      reminderHour: parsedHour.clamp(0, 23),
      reminderMinute: parsedMinute.clamp(0, 59),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.weekStartDay == weekStartDay &&
        other.defaultServings == defaultServings &&
        other.themeMode == themeMode &&
        other.notificationsEnabled == notificationsEnabled &&
        other.reminderHour == reminderHour &&
        other.reminderMinute == reminderMinute;
  }

  @override
  int get hashCode => Object.hash(
        weekStartDay,
        defaultServings,
        themeMode,
        notificationsEnabled,
        reminderHour,
        reminderMinute,
      );
}
