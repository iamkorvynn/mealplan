import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/completion_ring.dart';
import '../widgets/meal_type_badge.dart';
import 'recipe_form_screen.dart';
import 'shopping_mode_screen.dart';
import 'slot_picker_sheet.dart';

/// Home dashboard showing today's meals, week progress, grocery status,
/// and quick actions in the Warm Kitchen Stitch layout.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final MealPlanController controller;
  final ValueChanged<int> onNavigateTab;

  static String _defaultSlotTime(MealType type) {
    return switch (type) {
      MealType.breakfast => '8:00 AM',
      MealType.lunch => '1:00 PM',
      MealType.dinner => '7:30 PM',
      MealType.snack => '4:00 PM',
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Brightness brightness = Theme.of(context).brightness;

    final DateTime today = controller.today;
    final String todayKey = controller.todayKey;
    final int filledSlots = controller.selectedWeekFilledSlotsCount;
    final double weekRatio = filledSlots / AppConstants.totalSlotsPerWeek;
    final int percent = (weekRatio * 100).round();

    final int totalGrocery = controller.totalGroceryCount;
    final int checkedGrocery = controller.checkedGroceryCount;
    final double groceryProgress =
        totalGrocery == 0 ? 0.0 : checkedGrocery / totalGrocery;

    final int dayIndex =
        today.difference(controller.selectedWeekStart).inDays.clamp(0, 6) + 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppDateUtils.formatFullDay(today).toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your Kitchen Hub',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: scheme.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Day $dayIndex of 7',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Week progress card with prominent CTA
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      CompletionRing(
                        progress: weekRatio,
                        centerTitle: '$percent%',
                        centerSubtitle:
                            '$filledSlots/${AppConstants.totalSlotsPerWeek} slots',
                        size: 92,
                        strokeWidth: 9,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Week Plan',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${controller.selectedWeekMeals.length} meals planned',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: weekRatio.clamp(0.0, 1.0),
                                minHeight: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => onNavigateTab(1),
                      icon: const Icon(Icons.calendar_view_week_outlined),
                      label: const Text('Plan Today'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Grocery list status card
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onNavigateTab(3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer.withValues(
                              alpha: 0.65,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.shopping_basket_outlined,
                            color: scheme.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Grocery List',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                totalGrocery == 0
                                    ? 'No items yet'
                                    : '${totalGrocery - checkedGrocery} items left',
                                style: textTheme.bodySmall?.copyWith(
                                  color: totalGrocery == 0
                                      ? scheme.onSurfaceVariant
                                      : scheme.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              '$checkedGrocery/$totalGrocery',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.secondary,
                              ),
                            ),
                            Text(
                              '${controller.recipes.length} saved recipes',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: groceryProgress,
                        minHeight: 7,
                        color: scheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick Actions
          Text(
            'Quick Actions',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: () => onNavigateTab(3),
                icon: const Icon(Icons.checklist_outlined),
                label: const Text('View Grocery List'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ShoppingModeScreen(
                        controller: controller,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Shopping Mode'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecipeFormScreen(controller: controller),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('New Recipe'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Today's meals at a glance
          Row(
            children: <Widget>[
              Text(
                "Today's Meals",
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('Open Week'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...MealType.values.map((MealType type) {
            final PlannedMeal? meal = controller.mealForSlot(todayKey, type);
            final Color slotColor = AppTheme.mealSlotColor(type, brightness);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    if (meal == null) {
                      showSlotPickerSheet(
                        context,
                        controller: controller,
                        dateKey: todayKey,
                        mealType: type,
                      );
                    } else {
                      onNavigateTab(1);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: meal != null
                                ? slotColor.withValues(alpha: 0.16)
                                : scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.6,
                                  ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            type.icon,
                            size: 22,
                            color: meal != null
                                ? slotColor
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  MealTypeBadge(mealType: type, compact: true),
                                  const SizedBox(width: 8),
                                  Text(
                                    _defaultSlotTime(type),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                meal != null
                                    ? meal.displayTitle(controller.recipesById)
                                    : 'Plan ${type.label.toLowerCase()}',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: meal != null
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: meal != null
                                      ? null
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              if (meal != null)
                                Text(
                                  '${type.label} · ${meal.servings} serv',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: meal != null
                                ? scheme.primaryContainer.withValues(
                                    alpha: 0.55,
                                  )
                                : scheme.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            meal != null ? Icons.chevron_right : Icons.add,
                            size: 18,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
