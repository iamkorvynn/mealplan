import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/meal_plan_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

/// Recipe library screen with Warm Kitchen search, category filter pills,
/// favorites filter, and creation FAB.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({
    super.key,
    required this.controller,
  });

  final MealPlanController controller;

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  MealType? _selectedType;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openAddRecipe() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeFormScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Recipe> filtered = widget.controller.filterRecipes(
      query: _searchCtrl.text,
      mealType: _selectedType,
      favoritesOnly: _favoritesOnly,
    );

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Recipe Library',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${widget.controller.recipes.length} saved',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search recipes or ingredients...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: <Widget>[
                FilterChip(
                  avatar: Icon(
                    _favoritesOnly ? Icons.star : Icons.star_border,
                    size: 16,
                    color: _favoritesOnly ? scheme.tertiary : null,
                  ),
                  label: const Text('Favorites'),
                  selected: _favoritesOnly,
                  onSelected: (bool value) {
                    setState(() => _favoritesOnly = value);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedType == null,
                  onSelected: (_) {
                    setState(() => _selectedType = null);
                  },
                ),
                ...MealType.values.map((MealType type) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(type.label),
                      selected: _selectedType == type,
                      onSelected: (_) {
                        setState(() {
                          _selectedType = _selectedType == type ? null : type;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: widget.controller.recipes.isEmpty
                        ? 'Your recipe library is empty'
                        : 'No matching recipes',
                    subtitle: widget.controller.recipes.isEmpty
                        ? 'Save your go-to meals with ingredients so weekly planning and grocery lists build themselves.'
                        : 'Try clearing a filter or searching with another keyword.',
                    actionLabel: widget.controller.recipes.isEmpty
                        ? 'Add First Recipe'
                        : null,
                    onAction: widget.controller.recipes.isEmpty
                        ? _openAddRecipe
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final Recipe recipe = filtered[index];
                      return RecipeCard(
                        recipe: recipe,
                        onToggleFavorite: () {
                          widget.controller.toggleRecipeFavorite(recipe);
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecipeDetailScreen(
                                controller: widget.controller,
                                recipeId: recipe.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Add Recipe'),
      ),
    );
  }
}
