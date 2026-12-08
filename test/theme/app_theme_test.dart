import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/models/meal_type.dart';
import 'package:mealplan/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('lightTheme configures Material 3 with light brightness and basil primary', () {
      final ThemeData light = AppTheme.lightTheme();
      expect(light.useMaterial3, isTrue);
      expect(light.colorScheme.brightness, Brightness.light);
      expect(light.colorScheme.primary, AppTheme.basilGreen);
      expect(light.colorScheme.secondary, AppTheme.citrusOrange);
      expect(light.scaffoldBackgroundColor, AppTheme.warmCream);
    });

    test('darkTheme configures Material 3 with dark brightness and readable surface', () {
      final ThemeData dark = AppTheme.darkTheme();
      expect(dark.useMaterial3, isTrue);
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.colorScheme.primary, AppTheme.lightGreenAccent);
      expect(dark.scaffoldBackgroundColor, AppTheme.darkOliveSurface);
    });

    test('both themes configure floating snackbars, 16dp rounded cards, and citrus checkboxes', () {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.lightTheme(),
        AppTheme.darkTheme(),
      ]) {
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(theme.navigationBarTheme.height, 70);
        expect(theme.cardTheme.margin, EdgeInsets.zero);
        expect(theme.inputDecorationTheme.filled, isTrue);
        final RoundedRectangleBorder cardShape =
            theme.cardTheme.shape! as RoundedRectangleBorder;
        expect(cardShape.borderRadius, BorderRadius.circular(16));
        expect(
          theme.checkboxTheme.fillColor?.resolve(<WidgetState>{
            WidgetState.selected,
          }),
          isNotNull,
        );
      }
    });

    test('categoryDotColor and mealSlotColor return distinct colors in light and dark mode', () {
      for (final Brightness brightness in Brightness.values) {
        final Set<Color> catColors = GroceryCategory.values
            .map((GroceryCategory c) => AppTheme.categoryDotColor(c, brightness))
            .toSet();
        expect(catColors.length, GroceryCategory.values.length);

        final Set<Color> mealColors = MealType.values
            .map((MealType m) => AppTheme.mealSlotColor(m, brightness))
            .toSet();
        expect(mealColors.length, MealType.values.length);
      }
    });
  });
}
