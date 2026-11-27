import '../models/grocery_category.dart';
import 'ingredient_normalizer.dart';

/// Auto-guesses a [GroceryCategory] from an ingredient name using a built-in keyword map.
class CategoryGuesser {
  CategoryGuesser._();

  /// Multi-word phrases evaluated before single words so compound staples
  /// like "coconut milk" or "tomato paste" map to pantry rather than dairy/produce.
  static const Map<GroceryCategory, List<String>> _phraseMap =
      <GroceryCategory, List<String>>{
    GroceryCategory.pantry: <String>[
      'apple cider vinegar',
      'baking powder',
      'baking soda',
      'basil pesto',
      'brown sugar',
      'chili flakes',
      'coconut milk',
      'garam masala',
      'maple syrup',
      'olive oil',
      'peanut butter',
      'soy sauce',
      'tomato paste',
    ],
    GroceryCategory.dairy: <String>[
      'almond milk',
      'cream cheese',
      'greek yogurt',
      'half and half',
      'oat milk',
      'sour cream',
    ],
    GroceryCategory.meat: <String>[
      'ground beef',
      'ground turkey',
    ],
    GroceryCategory.produce: <String>[
      'bell pepper',
      'green bean',
      'sweet potato',
    ],
  };

  static const Map<GroceryCategory, List<String>> _keywordMap =
      <GroceryCategory, List<String>>{
    GroceryCategory.produce: <String>[
      'apple',
      'avocado',
      'basil',
      'banana',
      'berry',
      'broccoli',
      'cabbage',
      'carrot',
      'cauliflower',
      'celery',
      'chive',
      'cilantro',
      'coriander',
      'cucumber',
      'eggplant',
      'garlic',
      'ginger',
      'grape',
      'herb',
      'kale',
      'lemon',
      'lettuce',
      'lime',
      'mango',
      'mint',
      'mushroom',
      'onion',
      'orange',
      'parsley',
      'peach',
      'pear',
      'pea',
      'pepper',
      'pineapple',
      'potato',
      'pumpkin',
      'radish',
      'rosemary',
      'salad',
      'scallion',
      'shallot',
      'spinach',
      'squash',
      'strawberry',
      'tomato',
      'zucchini',
    ],
    GroceryCategory.dairy: <String>[
      'butter',
      'buttermilk',
      'cheddar',
      'cheese',
      'cream',
      'egg',
      'feta',
      'ghee',
      'kefir',
      'milk',
      'mozzarella',
      'paneer',
      'parmesan',
      'ricotta',
      'whey',
      'yogurt',
    ],
    GroceryCategory.meat: <String>[
      'bacon',
      'beef',
      'breast',
      'chicken',
      'cod',
      'crab',
      'duck',
      'fish',
      'ham',
      'lamb',
      'mince',
      'mutton',
      'pork',
      'prawn',
      'prosciutto',
      'salmon',
      'sausage',
      'scallop',
      'seafood',
      'shrimp',
      'steak',
      'thigh',
      'tilapia',
      'tofu',
      'trout',
      'tuna',
      'turkey',
    ],
    GroceryCategory.pantry: <String>[
      'almond',
      'bagel',
      'barley',
      'bean',
      'bread',
      'broth',
      'can',
      'cereal',
      'chickpea',
      'cinnamon',
      'cocoa',
      'coffee',
      'cornstarch',
      'couscous',
      'cumin',
      'curry',
      'flour',
      'honey',
      'hummus',
      'jam',
      'ketchup',
      'lentil',
      'mayo',
      'mayonnaise',
      'mustard',
      'noodle',
      'nut',
      'oat',
      'oil',
      'oregano',
      'paprika',
      'pasta',
      'pesto',
      'quinoa',
      'rice',
      'salsa',
      'salt',
      'sauce',
      'sesame',
      'spaghetti',
      'spice',
      'sriracha',
      'stock',
      'sugar',
      'syrup',
      'tahini',
      'tea',
      'thyme',
      'tortellini',
      'tortilla',
      'turmeric',
      'vanilla',
      'vinegar',
      'walnut',
      'yeast',
    ],
  };

  /// Returns the best matching [GroceryCategory] for [ingredientName].
  static GroceryCategory guess(String ingredientName) {
    final String normalized = IngredientNormalizer.normalizeName(ingredientName);
    if (normalized.isEmpty) {
      return GroceryCategory.other;
    }

    for (final MapEntry<GroceryCategory, List<String>> entry
        in _phraseMap.entries) {
      for (final String phrase in entry.value) {
        if (_matchesWordBoundary(normalized, phrase)) {
          return entry.key;
        }
      }
    }

    for (final MapEntry<GroceryCategory, List<String>> entry
        in _keywordMap.entries) {
      for (final String keyword in entry.value) {
        if (_matchesWordBoundary(normalized, keyword)) {
          return entry.key;
        }
      }
    }

    return GroceryCategory.other;
  }

  static bool _matchesWordBoundary(String normalized, String keyword) {
    final String escaped = RegExp.escape(keyword);
    final RegExp pattern = RegExp('(?:^|\\s)$escaped(?:s|es|ies)?(?:\$|\\s)');
    if (pattern.hasMatch(normalized)) {
      return true;
    }
    // Handle y -> ies pluralization (e.g. berry -> berries)
    if (keyword.endsWith('y') && keyword.length > 2) {
      final String stem = RegExp.escape(
        keyword.substring(0, keyword.length - 1),
      );
      if (RegExp('(?:^|\\s)${stem}ies(?:\$|\\s)').hasMatch(normalized)) {
        return true;
      }
    }
    return false;
  }
}
