import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/completion_ring.dart';
import 'recipe_form_screen.dart';
import 'shopping_mode_screen.dart';
import 'slot_picker_sheet.dart';

/// Home dashboard showing today's meals, week completion ring, grocery progress,
/// and quick actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final MealPlanController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final DateTime today = controller.today;
    final String todayKey = controller.todayKey;
    final int filledSlots = controller.selectedWeekFilledSlotsCount;
    final double weekRatio = filledSlots / AppConstants.totalSlotsPerWeek;
    final int percent = (weekRatio * 100).round();

    final int totalGrocery = controller.totalGroceryCount;
    final int checkedGrocery = controller.checkedGroceryCount;
    final double groceryProgress =
        totalGrocery == 0 ? 0.0 : checkedGrocery / totalGrocery;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppDateUtils.formatFullDay(today),
            style: textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your Kitchen Hub',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Week completion & grocery progress cards
          Row(
            children: <Widget>[
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        CompletionRing(
                          progress: weekRatio,
                          centerTitle: '$percent%',
                          centerSubtitle:
                              '$filledSlots/${AppConstants.totalSlotsPerWeek} slots',
                          size: 104,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Week Plan',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${controller.selectedWeekMeals.length} meals planned',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onNavigateTab(3),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.shopping_cart_outlined,
                                color: scheme.secondary,
                              ),
                              const Spacer(),
                              Text(
                                '$checkedGrocery/$totalGrocery',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Grocery List',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            totalGrocery == 0
                                ? 'No items yet'
                                : '${totalGrocery - checkedGrocery} items left',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: groceryProgress,
                              minHeight: 8,
                              color: scheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${controller.recipes.length} saved recipes',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick actions
          Text(
            'Quick Actions',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => onNavigateTab(1),
                icon: const Icon(Icons.calendar_view_week_outlined),
                label: const Text('Plan Today'),
              ),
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
                  fontWeight: FontWeight.w700,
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: MealType.values.map((MealType type) {
                  final PlannedMeal? meal = controller.mealForSlot(
                    todayKey,
                    type,
                  );
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                    leading: CircleAvatar(
                      backgroundColor: meal != null
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      child: Icon(
                        type.icon,
                        size: 20,
                        color: meal != null
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      meal != null
                          ? meal.displayTitle(controller.recipesById)
                          : 'Plan ${type.label.toLowerCase()}',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight:
                            meal != null ? FontWeight.w600 : FontWeight.normal,
                        color: meal != null ? null : scheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Text(
                      meal != null
                          ? '${type.label} · ${meal.servings} serv'
                          : type.label,
                    ),
                    trailing: Icon(
                      meal != null ? Icons.chevron_right : Icons.add,
                      color: scheme.primary,
                    ),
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
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
