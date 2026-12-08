import 'package:material_ui/material_ui.dart';

import '../models/grocery_category.dart';
import '../models/meal_type.dart';

/// Material 3 Warm Kitchen theme definitions and food-category color helpers
/// for MealPlan.
class AppTheme {
  AppTheme._();

  static const Color basilGreen = Color(0xFF2E6F40);
  static const Color lightGreenAccent = Color(0xFF7AD68E);
  static const Color citrusOrange = Color(0xFFD96B27);
  static const Color saffronAmber = Color(0xFFDF9A2B);
  static const Color warmCream = Color(0xFFFAF8F3);
  static const Color warmSurfaceLow = Color(0xFFF5F3EE);
  static const Color warmCardLight = Color(0xFFFFFFFF);
  static const Color warmBorderLight = Color(0xFFE2DDD3);
  static const Color darkOliveSurface = Color(0xFF131712);
  static const Color darkOliveCard = Color(0xFF1C221A);
  static const Color darkOliveBorder = Color(0xFF2E372C);

  /// Distinct natural dot color for a grocery aisle [category].
  static Color categoryDotColor(
    GroceryCategory category,
    Brightness brightness,
  ) {
    final bool isDark = brightness == Brightness.dark;
    return switch (category) {
      GroceryCategory.produce => isDark ? lightGreenAccent : basilGreen,
      GroceryCategory.dairy =>
        isDark ? const Color(0xFFF3C669) : saffronAmber,
      GroceryCategory.meat =>
        isDark ? const Color(0xFFFFB68B) : citrusOrange,
      GroceryCategory.pantry =>
        isDark ? const Color(0xFFD7B48F) : const Color(0xFF8C6239),
      GroceryCategory.other =>
        isDark ? const Color(0xFFA5B2A7) : const Color(0xFF637065),
    };
  }

  /// Accent color associated with each daily [MealType] slot.
  static Color mealSlotColor(MealType mealType, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return switch (mealType) {
      MealType.breakfast =>
        isDark ? const Color(0xFFF3C669) : saffronAmber,
      MealType.lunch => isDark ? lightGreenAccent : basilGreen,
      MealType.dinner =>
        isDark ? const Color(0xFFFFB68B) : citrusOrange,
      MealType.snack =>
        isDark ? const Color(0xFFA5B2A7) : const Color(0xFF637065),
    };
  }

  /// Light Material 3 Warm Kitchen theme.
  static ThemeData lightTheme() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: basilGreen,
      brightness: Brightness.light,
      primary: basilGreen,
      secondary: citrusOrange,
      tertiary: saffronAmber,
      surface: warmCream,
    );
    return _buildTheme(scheme);
  }

  /// Dark Material 3 Dark Olive theme.
  static ThemeData darkTheme() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: basilGreen,
      brightness: Brightness.dark,
      primary: lightGreenAccent,
      secondary: const Color(0xFFFFB68B),
      tertiary: const Color(0xFFF3C669),
      surface: darkOliveSurface,
    );
    return _buildTheme(scheme);
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color borderColor = isDark ? darkOliveBorder : warmBorderLight;
    final Color cardColor = isDark ? darkOliveCard : warmCardLight;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor.withValues(alpha: 0.85)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF222920) : warmSurfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        fillColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? scheme.secondary : citrusOrange;
          }
          return null;
        }),
        checkColor: WidgetStatePropertyAll<Color>(
          isDark ? scheme.onSecondary : Colors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? basilGreen.withValues(alpha: 0.45)
            : const Color(0xFFD5EEDC),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor.withValues(alpha: 0.75),
        thickness: 1,
      ),
    );
  }
}
