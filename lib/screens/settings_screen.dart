import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/confirm_dialog.dart';

/// Application settings screen for week start day, default servings, theme,
/// local prep reminders, and clearing all local data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  Future<void> _pickReminderTime(
    BuildContext context,
    AppSettings settings,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked != null) {
      await controller.updateSettings(
        settings.copyWith(
          reminderHour: picked.hour,
          reminderMinute: picked.minute,
        ),
      );
    }
  }

  Future<void> _confirmClearAllData(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Clear All Data',
      message:
          'This will permanently delete all recipes, planned meals, grocery lists, and preferences.',
      confirmLabel: 'Clear Everything',
      isDestructive: true,
    );
    if (!confirmed) return;

    await controller.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('All local data cleared')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final AppSettings settings = controller.settings;
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final String formattedTime = TimeOfDay(
          hour: settings.reminderHour,
          minute: settings.reminderMinute,
        ).format(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: <Widget>[
              _SettingsSectionLabel(
                icon: Icons.restaurant_menu,
                color: scheme.primary,
                title: 'Planning Preferences',
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text(
                        'Week starts on',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: DropdownButton<int>(
                        value: settings.weekStartDay,
                        underline: const SizedBox.shrink(),
                        items: List<int>.generate(7, (int i) => i + 1)
                            .map((int weekday) {
                          return DropdownMenuItem<int>(
                            value: weekday,
                            child: Text(AppDateUtils.weekdayName(weekday)),
                          );
                        }).toList(),
                        onChanged: (int? value) {
                          if (value != null) {
                            controller.updateSettings(
                              settings.copyWith(weekStartDay: value),
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.people_outline),
                      title: const Text(
                        'Default servings',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('${settings.defaultServings} servings'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            tooltip: 'Decrease default servings',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: settings.defaultServings >
                                    AppConstants.minServings
                                ? () => controller.updateSettings(
                                      settings.copyWith(
                                        defaultServings:
                                            settings.defaultServings - 1,
                                      ),
                                    )
                                : null,
                          ),
                          Text(
                            '${settings.defaultServings}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Increase default servings',
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: settings.defaultServings <
                                    AppConstants.maxServings
                                ? () => controller.updateSettings(
                                      settings.copyWith(
                                        defaultServings:
                                            settings.defaultServings + 1,
                                      ),
                                    )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SettingsSectionLabel(
                icon: Icons.palette_outlined,
                color: scheme.primary,
                title: 'Appearance',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text(
                        'Theme Mode',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose how MealPlan looks on your device',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<AppThemeMode>(
                        segments: AppThemeMode.values.map((AppThemeMode mode) {
                          return ButtonSegment<AppThemeMode>(
                            value: mode,
                            label: Text(mode.label),
                          );
                        }).toList(),
                        selected: <AppThemeMode>{settings.themeMode},
                        onSelectionChanged: (Set<AppThemeMode> selection) {
                          controller.updateSettings(
                            settings.copyWith(themeMode: selection.first),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SettingsSectionLabel(
                icon: Icons.notifications_none_outlined,
                color: scheme.primary,
                title: 'Notifications',
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text(
                        'Daily meal prep reminder',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Local on-device notification'),
                      value: settings.notificationsEnabled,
                      onChanged: (bool value) {
                        controller.updateSettings(
                          settings.copyWith(notificationsEnabled: value),
                        );
                      },
                    ),
                    if (settings.notificationsEnabled) ...<Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.access_time),
                        title: const Text(
                          'Reminder time',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: TextButton(
                          onPressed: () =>
                              _pickReminderTime(context, settings),
                          child: Text(formattedTime),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SettingsSectionLabel(
                icon: Icons.storage_outlined,
                color: scheme.error,
                title: 'Local Storage',
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: scheme.errorContainer.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.delete_forever_outlined,
                      color: scheme.error,
                    ),
                  ),
                  title: Text(
                    'Clear All Data',
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Reset recipes, weekly plans, grocery list, and settings',
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: scheme.error,
                  ),
                  onTap: () => _confirmClearAllData(context),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'MealPlan • v1.1.0',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel({
    required this.icon,
    required this.color,
    required this.title,
  });

  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
