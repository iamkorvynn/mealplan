import 'package:material_ui/material_ui.dart';

import '../services/meal_plan_controller.dart';
import 'dashboard_screen.dart';
import 'grocery_list_screen.dart';
import 'recipes_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'week_planner_screen.dart';

/// Top-level navigation shell hosting the 5 primary MealPlan sections and
/// linking to [SettingsScreen].
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = <String>[
    'MealPlan',
    'Week Planner',
    'Recipes',
    'Grocery List',
    'Plan Stats',
  ];

  void _setTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        if (!widget.controller.isInitialized && widget.controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final Widget body = switch (_selectedIndex) {
          0 => DashboardScreen(
              controller: widget.controller,
              onNavigateTab: _setTab,
            ),
          1 => WeekPlannerScreen(controller: widget.controller),
          2 => RecipesScreen(controller: widget.controller),
          3 => GroceryListScreen(controller: widget.controller),
          4 => StatsScreen(controller: widget.controller),
          _ => DashboardScreen(
              controller: widget.controller,
              onNavigateTab: _setTab,
            ),
        };

        final int remainingGrocery =
            widget.controller.totalGroceryCount -
            widget.controller.checkedGroceryCount;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _titles[_selectedIndex],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(
                        controller: widget.controller,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _setTab,
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_view_week_outlined),
                selectedIcon: Icon(Icons.calendar_view_week),
                label: 'Planner',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Recipes',
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: remainingGrocery,
                  isLabelVisible: remainingGrocery > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge.count(
                  count: remainingGrocery,
                  isLabelVisible: remainingGrocery > 0,
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Grocery',
              ),
              const NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Stats',
              ),
            ],
          ),
        );
      },
    );
  }
}
