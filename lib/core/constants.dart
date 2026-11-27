/// Core application-wide constants for MealPlan.
class AppConstants {
  AppConstants._();

  static const String appName = 'MealPlan';
  static const int daysPerWeek = 7;
  static const int slotsPerDay = 4;
  static const int totalSlotsPerWeek = daysPerWeek * slotsPerDay;

  static const int defaultServings = 2;
  static const int minServings = 1;
  static const int maxServings = 24;

  static const int defaultWeekStartDay = DateTime.monday;
  static const int defaultReminderHour = 18;
  static const int defaultReminderMinute = 0;

  static const String databaseName = 'mealplan.db';
  static const int databaseVersion = 1;

  static const List<String> commonUnits = <String>[
    'pcs',
    'g',
    'kg',
    'ml',
    'L',
    'cup',
    'tbsp',
    'tsp',
    'oz',
    'lb',
    'clove',
    'slice',
    'can',
    'bunch',
  ];
}
