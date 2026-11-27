# MealPlan

A local-only weekly meal planner and auto grocery list Flutter application built with Material 3.

## Features

- **Dashboard:** Today's meals at a glance, weekly completion ring, grocery progress, and quick actions.
- **Weekly Planner:** 7-day grid with Breakfast, Lunch, Dinner, and Snack slots; recipe picker and quick custom meals; move, edit, remove, and week navigation.
- **Recipe Library:** Reusable recipes with meal type, prep time, servings, categorized ingredients, notes, search, filter, and favorites.
- **Auto Grocery List:** Automatically aggregates ingredients across the week's planned meals (normalizing names and summing matching units), groups by category, tracks per-meal contributions, and supports manual edits/additions.
- **Shopping Mode:** Focused high-contrast checklist with large tap targets, live progress tracking, and clear-checked action.
- **Plan Stats:** Weekly slot completion, most-cooked recipes, distinct ingredients count, and week-over-week planned meal comparison.
- **Settings:** Configurable week start day, default servings, theme mode, optional local prep reminder, and clear-data reset.

## Architecture

- `lib/models/` — Immutable domain models (`Recipe`, `Ingredient`, `PlannedMeal`, `GroceryItem`, `PlanStats`, `AppSettings`).
- `lib/utils/` — Pure business logic (`GroceryAggregator`, `CategoryGuesser`, `IngredientNormalizer`, `QuantityFormatter`, `StatsCalculator`, `AppDateUtils`, `Validators`).
- `lib/services/` — SQLite persistence (`DatabaseHelper`, `SqliteMealPlanRepository`), in-memory repository, local notification service, and `MealPlanController`.
- `lib/widgets/` — Reusable Material 3 UI components.
- `lib/screens/` — Application screens (`DashboardScreen`, `WeekPlannerScreen`, `RecipesScreen`, `GroceryListScreen`, `ShoppingModeScreen`, `StatsScreen`, `SettingsScreen`).

## Local Build & Test

```bash
flutter pub get
flutter analyze
flutter test
JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true" flutter build apk --release
```
