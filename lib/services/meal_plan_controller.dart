import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../utils/utils.dart';
import 'meal_plan_repository.dart';
import 'notification_service.dart';

/// Central application state controller coordinating recipes, weekly plans,
/// auto-generated grocery lists, statistics, and settings.
class MealPlanController extends ChangeNotifier {
  MealPlanController({
    required this.repository,
    ReminderScheduler? reminderScheduler,
    DateTime Function()? clock,
  }) : _reminderScheduler = reminderScheduler ?? NoOpReminderScheduler(),
       _clock = clock ?? DateTime.now {
    _selectedWeekStart = AppDateUtils.startOfWeek(_clock());
  }

  final MealPlanRepository repository;
  final ReminderScheduler _reminderScheduler;
  final DateTime Function() _clock;

  bool _isLoading = false;
  bool _isInitialized = false;
  AppSettings _settings = const AppSettings.defaults();
  late DateTime _selectedWeekStart;

  List<Recipe> _recipes = <Recipe>[];
  List<PlannedMeal> _plannedMeals = <PlannedMeal>[];
  List<GroceryItem> _groceryItems = <GroceryItem>[];

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  AppSettings get settings => _settings;
  DateTime get selectedWeekStart => _selectedWeekStart;
  String get selectedWeekStartKey => AppDateUtils.dateKey(_selectedWeekStart);
  DateTime get today => AppDateUtils.stripTime(_clock());
  String get todayKey => AppDateUtils.dateKey(today);

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  List<PlannedMeal> get plannedMeals => List<PlannedMeal>.unmodifiable(_plannedMeals);
  List<GroceryItem> get groceryItems => List<GroceryItem>.unmodifiable(_groceryItems);

  Map<String, Recipe> get recipesById => <String, Recipe>{
        for (final Recipe r in _recipes) r.id: r,
      };

  /// Loads initial local data without seeding any demo records.
  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      await repository.initialize();
      _settings = await repository.getSettings();
      _selectedWeekStart = AppDateUtils.startOfWeek(
        _clock(),
        weekStartDay: _settings.weekStartDay,
      );
      _recipes = await repository.getAllRecipes();
      _plannedMeals = await repository.getAllPlannedMeals();
      await _loadOrSyncGroceryForWeek(selectedWeekStartKey);
      _isInitialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Week Navigation
  // ---------------------------------------------------------------------------

  bool get isViewingThisWeek {
    final DateTime currentWeekStart = AppDateUtils.startOfWeek(
      _clock(),
      weekStartDay: _settings.weekStartDay,
    );
    return AppDateUtils.isSameDay(_selectedWeekStart, currentWeekStart);
  }

  Future<void> goToPreviousWeek() async {
    _selectedWeekStart = AppDateUtils.previousWeek(_selectedWeekStart);
    await _loadOrSyncGroceryForWeek(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> goToNextWeek() async {
    _selectedWeekStart = AppDateUtils.nextWeek(_selectedWeekStart);
    await _loadOrSyncGroceryForWeek(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> goToThisWeek() async {
    _selectedWeekStart = AppDateUtils.startOfWeek(
      _clock(),
      weekStartDay: _settings.weekStartDay,
    );
    await _loadOrSyncGroceryForWeek(selectedWeekStartKey);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Planned Meal Queries & Mutations
  // ---------------------------------------------------------------------------

  List<DateTime> get selectedWeekDays => AppDateUtils.weekDays(_selectedWeekStart);

  List<PlannedMeal> mealsForWeek(DateTime weekStart) {
    final Set<String> keys = AppDateUtils.weekDateKeys(weekStart).toSet();
    return _plannedMeals
        .where((PlannedMeal m) => keys.contains(m.dateKey))
        .toList();
  }

  List<PlannedMeal> get selectedWeekMeals => mealsForWeek(_selectedWeekStart);

  List<PlannedMeal> mealsForDate(String dateKey) {
    final List<PlannedMeal> list = _plannedMeals
        .where((PlannedMeal m) => m.dateKey == dateKey)
        .toList();
    list.sort(
      (PlannedMeal a, PlannedMeal b) =>
          a.mealType.sortOrder.compareTo(b.mealType.sortOrder),
    );
    return list;
  }

  PlannedMeal? mealForSlot(String dateKey, MealType mealType) {
    for (final PlannedMeal meal in _plannedMeals) {
      if (meal.dateKey == dateKey && meal.mealType == mealType) {
        return meal;
      }
    }
    return null;
  }

  List<PlannedMeal> mealsForSlot(String dateKey, MealType mealType) {
    return _plannedMeals
        .where(
          (PlannedMeal m) => m.dateKey == dateKey && m.mealType == mealType,
        )
        .toList();
  }

  int get selectedWeekFilledSlotsCount {
    final Set<String> slots = selectedWeekMeals
        .map((PlannedMeal m) => '${m.dateKey}::${m.mealType.key}')
        .toSet();
    return slots.length;
  }

  /// Adds a recipe or quick custom meal into a day's meal slot.
  Future<PlannedMeal> addPlannedMeal({
    required String dateKey,
    required MealType mealType,
    String? recipeId,
    String? customTitle,
    String notes = '',
    int? servings,
  }) async {
    final Recipe? recipe = recipeId != null ? recipesById[recipeId] : null;
    final int resolvedServings =
        servings ?? recipe?.servings ?? _settings.defaultServings;

    final PlannedMeal meal = PlannedMeal(
      id: IdGenerator.next('meal'),
      dateKey: dateKey,
      mealType: mealType,
      recipeId: recipeId,
      customTitle: recipeId == null ? customTitle?.trim() : null,
      notes: notes.trim(),
      servings: resolvedServings,
      createdAt: _clock(),
    );

    await repository.savePlannedMeal(meal);
    _plannedMeals = await repository.getAllPlannedMeals();
    await _syncAffectedWeekGrocery(dateKey);
    notifyListeners();
    return meal;
  }

  /// Updates an existing planned meal's details (servings, notes, recipe, or title).
  Future<void> updatePlannedMeal(PlannedMeal updated) async {
    await repository.savePlannedMeal(updated);
    _plannedMeals = await repository.getAllPlannedMeals();
    await _syncAffectedWeekGrocery(updated.dateKey);
    notifyListeners();
  }

  /// Moves [meal] to [targetDateKey] and [targetMealType], swapping if occupied.
  Future<void> movePlannedMeal({
    required PlannedMeal meal,
    required String targetDateKey,
    required MealType targetMealType,
  }) async {
    if (meal.dateKey == targetDateKey && meal.mealType == targetMealType) {
      return;
    }

    final PlannedMeal? occupant = mealForSlot(targetDateKey, targetMealType);
    final List<PlannedMeal> updates = <PlannedMeal>[
      meal.copyWith(dateKey: targetDateKey, mealType: targetMealType),
    ];
    if (occupant != null && occupant.id != meal.id) {
      updates.add(
        occupant.copyWith(dateKey: meal.dateKey, mealType: meal.mealType),
      );
    }

    await repository.savePlannedMeals(updates);
    _plannedMeals = await repository.getAllPlannedMeals();
    await _syncAffectedWeekGrocery(meal.dateKey);
    if (_weekStartKeyForDateKey(targetDateKey) !=
        _weekStartKeyForDateKey(meal.dateKey)) {
      await _syncAffectedWeekGrocery(targetDateKey);
    }
    notifyListeners();
  }

  /// Removes a planned meal and refreshes the week's grocery list.
  Future<void> deletePlannedMeal(PlannedMeal meal) async {
    await repository.deletePlannedMeal(meal.id);
    _plannedMeals = await repository.getAllPlannedMeals();
    await _syncAffectedWeekGrocery(meal.dateKey);
    notifyListeners();
  }

  /// Copies planned meals from [sourceWeekStart] into [targetWeekStart].
  ///
  /// Skips slots in [targetWeekStart] that already contain a meal unless
  /// [overwrite] is `true`. Returns the number of meals copied.
  Future<int> copyWeekPlan({
    required DateTime sourceWeekStart,
    required DateTime targetWeekStart,
    bool overwrite = false,
  }) async {
    final List<String> sourceKeys = AppDateUtils.weekDateKeys(sourceWeekStart);
    final List<String> targetKeys = AppDateUtils.weekDateKeys(targetWeekStart);
    final List<PlannedMeal> sourceMeals = mealsForWeek(sourceWeekStart);
    if (sourceMeals.isEmpty) return 0;

    final List<PlannedMeal> toSave = <PlannedMeal>[];
    for (final PlannedMeal src in sourceMeals) {
      final int dayIdx = sourceKeys.indexOf(src.dateKey);
      if (dayIdx < 0 || dayIdx >= targetKeys.length) continue;
      final String destDateKey = targetKeys[dayIdx];
      final PlannedMeal? existing = mealForSlot(destDateKey, src.mealType);
      if (existing != null && !overwrite) continue;

      toSave.add(
        PlannedMeal(
          id: existing?.id ?? IdGenerator.next('meal'),
          dateKey: destDateKey,
          mealType: src.mealType,
          recipeId: src.recipeId,
          customTitle: src.customTitle,
          notes: src.notes,
          servings: src.servings,
          createdAt: _clock(),
        ),
      );
    }

    if (toSave.isEmpty) return 0;
    await repository.savePlannedMeals(toSave);
    _plannedMeals = await repository.getAllPlannedMeals();
    final String targetWeekKey = AppDateUtils.dateKey(targetWeekStart);
    await _syncGroceryForWeekStart(targetWeekStart, targetWeekKey);
    if (targetWeekKey == selectedWeekStartKey) {
      _groceryItems = await _getSortedGroceryItems(targetWeekKey);
    }
    notifyListeners();
    return toSave.length;
  }

  /// Removes all planned meals in [weekStart] and updates its grocery list.
  Future<int> clearWeekPlan(DateTime weekStart) async {
    final List<PlannedMeal> meals = mealsForWeek(weekStart);
    if (meals.isEmpty) return 0;

    for (final PlannedMeal meal in meals) {
      await repository.deletePlannedMeal(meal.id);
    }
    _plannedMeals = await repository.getAllPlannedMeals();
    final String weekKey = AppDateUtils.dateKey(weekStart);
    await _syncGroceryForWeekStart(weekStart, weekKey);
    if (weekKey == selectedWeekStartKey) {
      _groceryItems = await _getSortedGroceryItems(weekKey);
    }
    notifyListeners();
    return meals.length;
  }

  /// Promotes a quick custom [meal] into a saved [Recipe] and links the slot.
  Future<Recipe?> saveCustomMealAsRecipe(PlannedMeal meal) async {
    if (!meal.isCustom) return recipesById[meal.recipeId];
    final String title = (meal.customTitle ?? '').trim();
    if (title.isEmpty) return null;

    final Recipe created = await addRecipe(
      name: title,
      mealType: meal.mealType,
      servings: meal.servings,
      ingredients: const <Ingredient>[],
      notes: meal.notes,
    );
    await updatePlannedMeal(
      meal.copyWith(
        recipeId: created.id,
        clearCustomTitle: true,
      ),
    );
    return created;
  }

  // ---------------------------------------------------------------------------
  // Recipe Library
  // ---------------------------------------------------------------------------

  List<Recipe> filterRecipes({
    String query = '',
    MealType? mealType,
    bool favoritesOnly = false,
  }) {
    final String q = query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      if (favoritesOnly && !recipe.isFavorite) return false;
      if (mealType != null && recipe.mealType != mealType) return false;
      if (q.isEmpty) return true;
      final bool nameMatch = recipe.name.toLowerCase().contains(q);
      final bool ingMatch = recipe.ingredients.any(
        (Ingredient i) => i.name.toLowerCase().contains(q),
      );
      return nameMatch || ingMatch;
    }).toList();
  }

  Future<Recipe> addRecipe({
    required String name,
    required MealType mealType,
    int? prepTimeMinutes,
    required int servings,
    required List<Ingredient> ingredients,
    String notes = '',
    bool isFavorite = false,
  }) async {
    final DateTime now = _clock();
    final Recipe recipe = Recipe(
      id: IdGenerator.next('rec'),
      name: name.trim(),
      mealType: mealType,
      prepTimeMinutes: prepTimeMinutes,
      servings: servings,
      ingredients: ingredients
          .map(
            (Ingredient i) => i.copyWith(
              id: i.id ?? IdGenerator.next('ing'),
              name: i.name.trim(),
              unit: i.unit.trim(),
            ),
          )
          .toList(),
      notes: notes.trim(),
      isFavorite: isFavorite,
      createdAt: now,
      updatedAt: now,
    );
    await repository.saveRecipe(recipe);
    _recipes = await repository.getAllRecipes();
    notifyListeners();
    return recipe;
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final Recipe updated = recipe.copyWith(
      name: recipe.name.trim(),
      notes: recipe.notes.trim(),
      updatedAt: _clock(),
      ingredients: recipe.ingredients
          .map(
            (Ingredient i) => i.copyWith(
              id: i.id ?? IdGenerator.next('ing'),
              name: i.name.trim(),
              unit: i.unit.trim(),
            ),
          )
          .toList(),
    );
    await repository.saveRecipe(updated);
    _recipes = await repository.getAllRecipes();
    await regenerateGroceryList(preserveEdits: true);
    notifyListeners();
  }

  Future<void> toggleRecipeFavorite(Recipe recipe) async {
    final Recipe toggled = recipe.copyWith(
      isFavorite: !recipe.isFavorite,
      updatedAt: _clock(),
    );
    await repository.saveRecipe(toggled);
    _recipes = await repository.getAllRecipes();
    notifyListeners();
  }

  Future<void> deleteRecipe(String recipeId) async {
    await repository.deleteRecipe(recipeId);
    _recipes = await repository.getAllRecipes();
    _plannedMeals = await repository.getAllPlannedMeals();
    await regenerateGroceryList(preserveEdits: true);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Grocery List & Shopping Mode
  // ---------------------------------------------------------------------------

  int get totalGroceryCount => _groceryItems.length;
  int get checkedGroceryCount =>
      _groceryItems.where((GroceryItem i) => i.isChecked).length;

  Map<GroceryCategory, List<GroceryItem>> get groupedGroceryItems {
    final Map<GroceryCategory, List<GroceryItem>> grouped =
        <GroceryCategory, List<GroceryItem>>{};
    for (final GroceryItem item in _groceryItems) {
      grouped.putIfAbsent(item.category, () => <GroceryItem>[]).add(item);
    }
    return grouped;
  }

  Future<void> toggleGroceryItemChecked(GroceryItem item) async {
    final GroceryItem updated = item.copyWith(isChecked: !item.isChecked);
    await repository.saveGroceryItem(updated);
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> addManualGroceryItem({
    required String name,
    required double quantity,
    required String unit,
    GroceryCategory? category,
  }) async {
    final String cleanName = IngredientNormalizer.formatDisplayName(name);
    final String normName = IngredientNormalizer.normalizeName(name);
    final String cleanUnit = unit.trim();
    final String normUnit = IngredientNormalizer.normalizeUnit(cleanUnit);
    final GroceryCategory resolvedCategory =
        category ?? CategoryGuesser.guess(cleanName);

    final GroceryItem item = GroceryItem(
      id: IdGenerator.next('groc'),
      weekStartKey: selectedWeekStartKey,
      name: cleanName,
      normalizedName: normName,
      quantity: quantity,
      unit: cleanUnit,
      normalizedUnit: normUnit,
      category: resolvedCategory,
      isManual: true,
      createdAt: _clock(),
    );
    await repository.saveGroceryItem(item);
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> updateGroceryItemQuantity({
    required GroceryItem item,
    required double newQuantity,
    String? newUnit,
    GroceryCategory? newCategory,
  }) async {
    final String unit = (newUnit ?? item.unit).trim();
    final GroceryItem updated = item.copyWith(
      quantity: newQuantity,
      unit: unit,
      normalizedUnit: IngredientNormalizer.normalizeUnit(unit),
      category: newCategory ?? item.category,
      isEdited: true,
    );
    await repository.saveGroceryItem(updated);
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> deleteGroceryItem(String itemId) async {
    await repository.deleteGroceryItem(itemId);
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> clearCheckedGroceryItems() async {
    final List<GroceryItem> remaining = _groceryItems
        .where((GroceryItem item) => !item.isChecked)
        .toList();
    await repository.replaceGroceryItemsForWeek(
      selectedWeekStartKey,
      remaining,
    );
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  Future<void> clearAllGroceryItems() async {
    await repository.clearGroceryItemsForWeek(selectedWeekStartKey);
    _groceryItems = <GroceryItem>[];
    notifyListeners();
  }

  /// Sets [isChecked] on every grocery item in the selected week.
  Future<void> setAllGroceryItemsChecked(bool checked) async {
    if (_groceryItems.isEmpty) return;
    final List<GroceryItem> updated = _groceryItems
        .map((GroceryItem item) => item.copyWith(isChecked: checked))
        .toList();
    await repository.replaceGroceryItemsForWeek(
      selectedWeekStartKey,
      updated,
    );
    _groceryItems = await _getSortedGroceryItems(selectedWeekStartKey);
    notifyListeners();
  }

  /// Regenerates the grocery list for [selectedWeekStart] from planned meals.
  Future<void> regenerateGroceryList({bool preserveEdits = false}) async {
    final String weekKey = selectedWeekStartKey;
    final List<PlannedMeal> weekMeals = mealsForWeek(_selectedWeekStart);
    final List<GroceryItem> generated = GroceryAggregator.aggregateFromMeals(
      weekStartKey: weekKey,
      meals: weekMeals,
      recipesById: recipesById,
      now: _clock(),
    );

    final List<GroceryItem> finalItems = preserveEdits
        ? GroceryAggregator.mergeWithExisting(
            generated: generated,
            existing: _groceryItems,
            preserveEdits: true,
          )
        : generated;

    await repository.replaceGroceryItemsForWeek(weekKey, finalItems);
    _groceryItems = await _getSortedGroceryItems(weekKey);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Statistics
  // ---------------------------------------------------------------------------

  PlanStats get currentWeekStats => StatsCalculator.compute(
        selectedWeekStart: _selectedWeekStart,
        allPlannedMeals: _plannedMeals,
        recipesById: recipesById,
      );

  // ---------------------------------------------------------------------------
  // Settings & Reset
  // ---------------------------------------------------------------------------

  Future<void> updateSettings(AppSettings updated) async {
    final bool weekStartChanged =
        updated.weekStartDay != _settings.weekStartDay;
    _settings = updated;
    await repository.saveSettings(updated);
    await _reminderScheduler.syncDailyReminder(
      enabled: updated.notificationsEnabled,
      hour: updated.reminderHour,
      minute: updated.reminderMinute,
    );

    if (weekStartChanged) {
      _selectedWeekStart = AppDateUtils.startOfWeek(
        _selectedWeekStart,
        weekStartDay: updated.weekStartDay,
      );
      await _loadOrSyncGroceryForWeek(selectedWeekStartKey);
    }
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await repository.clearAllData();
    await _reminderScheduler.cancelAll();
    _recipes = <Recipe>[];
    _plannedMeals = <PlannedMeal>[];
    _groceryItems = <GroceryItem>[];
    _settings = const AppSettings.defaults();
    _selectedWeekStart = AppDateUtils.startOfWeek(
      _clock(),
      weekStartDay: _settings.weekStartDay,
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Internal Grocery Sync Helpers
  // ---------------------------------------------------------------------------

  String _weekStartKeyForDateKey(String dateKey) {
    final DateTime date = AppDateUtils.parseDateKey(dateKey);
    final DateTime start = AppDateUtils.startOfWeek(
      date,
      weekStartDay: _settings.weekStartDay,
    );
    return AppDateUtils.dateKey(start);
  }

  Future<void> _syncAffectedWeekGrocery(String dateKey) async {
    final DateTime date = AppDateUtils.parseDateKey(dateKey);
    final DateTime weekStart = AppDateUtils.startOfWeek(
      date,
      weekStartDay: _settings.weekStartDay,
    );
    final String weekKey = AppDateUtils.dateKey(weekStart);
    await _syncGroceryForWeekStart(weekStart, weekKey);
    if (weekKey == selectedWeekStartKey) {
      _groceryItems = await _getSortedGroceryItems(weekKey);
    }
  }

  Future<void> _loadOrSyncGroceryForWeek(String weekKey) async {
    final List<GroceryItem> existing = await _getSortedGroceryItems(weekKey);
    if (existing.isEmpty) {
      await _syncGroceryForWeekStart(_selectedWeekStart, weekKey);
      _groceryItems = await _getSortedGroceryItems(weekKey);
    } else {
      _groceryItems = existing;
    }
  }

  Future<void> _syncGroceryForWeekStart(
    DateTime weekStart,
    String weekKey,
  ) async {
    final List<GroceryItem> existing = await repository.getGroceryItemsForWeek(
      weekKey,
    );
    final List<PlannedMeal> weekMeals = mealsForWeek(weekStart);
    final List<GroceryItem> generated = GroceryAggregator.aggregateFromMeals(
      weekStartKey: weekKey,
      meals: weekMeals,
      recipesById: recipesById,
      now: _clock(),
    );
    final List<GroceryItem> merged = GroceryAggregator.mergeWithExisting(
      generated: generated,
      existing: existing,
      preserveEdits: true,
    );
    await repository.replaceGroceryItemsForWeek(weekKey, merged);
  }

  Future<List<GroceryItem>> _getSortedGroceryItems(String weekKey) async {
    final List<GroceryItem> items = await repository.getGroceryItemsForWeek(
      weekKey,
    );
    GroceryAggregator.sortItems(items);
    return items;
  }
}
