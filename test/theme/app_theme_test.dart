import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('lightTheme configures Material 3 with light brightness and basil primary', () {
      final ThemeData light = AppTheme.lightTheme();
      expect(light.useMaterial3, isTrue);
      expect(light.colorScheme.brightness, Brightness.light);
      expect(light.colorScheme.primary, AppTheme.basilGreen);
      expect(light.colorScheme.secondary, AppTheme.citrusOrange);
    });

    test('darkTheme configures Material 3 with dark brightness and readable surface', () {
      final ThemeData dark = AppTheme.darkTheme();
      expect(dark.useMaterial3, isTrue);
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppTheme.darkOliveSurface);
    });

    test('both themes configure floating snackbars and rounded cards', () {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.lightTheme(),
        AppTheme.darkTheme(),
      ]) {
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(theme.navigationBarTheme.height, 70);
        expect(theme.cardTheme.margin, EdgeInsets.zero);
        expect(theme.inputDecorationTheme.filled, isTrue);
      }
    });
  });
}
