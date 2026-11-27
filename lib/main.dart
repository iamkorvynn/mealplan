import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'screens/home_shell.dart';
import 'services/database_helper.dart';
import 'services/meal_plan_controller.dart';
import 'services/notification_service.dart';
import 'services/sqlite_meal_plan_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final DatabaseHelper dbHelper = DatabaseHelper();
  final SqliteMealPlanRepository repository = SqliteMealPlanRepository(dbHelper);
  final NotificationService notifications = NotificationService();
  final MealPlanController controller = MealPlanController(
    repository: repository,
    reminderScheduler: notifications,
  );
  await controller.load();
  runApp(MealPlanApp(controller: controller));
}

/// Root Material 3 widget for the MealPlan application.
class MealPlanApp extends StatelessWidget {
  const MealPlanApp({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: controller.settings.themeMode.materialMode,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}
