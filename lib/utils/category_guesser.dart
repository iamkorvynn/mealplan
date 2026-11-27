import '../models/grocery_category.dart';
import 'ingredient_normalizer.dart';

/// Auto-guesses a [GroceryCategory] from an ingredient name using a built-in keyword map.
class CategoryGuesser {
  CategoryGuesser._();

  static const Map<GroceryCategory, List<String>> _keywordMap =
      <GroceryCategory, List<String>>{
    GroceryCategory.produce: <String>[
      'apple',
      'avocado',
      'banana',
      'basil',
      'bell pepper',
      'berry',
      'berries',
      'broccoli',
      'cabbage',
      'carrot',
      'cauliflower',
      'celery',
      'cilantro',
      'coriander',
      'cucumber',
      'eggplant',
      'garlic',
      'ginger',
      'grape',
      'green bean',
      'herb',
      'kale',
      'lemon',
      'lettuce',
      'lime',
      'mango',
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
      'salad',
      'scallion',
      'shallot',
      'spinach',
      'squash',
      'strawberry',
      'sweet potato',
      'tomato',
      'zucchini',
    ],
    GroceryCategory.dairy: <String>[
      'butter',
      'buttermilk',
      'cheddar',
      'cheese',
      'cream',
      'cream cheese',
      'egg',
      'eggs',
      'feta',
      'ghee',
      'greek yogurt',
      'half and half',
      'kefir',
      'milk',
      'mozzarella',
      'paneer',
      'parmesan',
      'ricotta',
      'sour cream',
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
      'ground beef',
      'ground turkey',
      'ham',
      'lamb',
      'mince',
      'mutton',
      'pork',
      'prawn',
      'prosciutto',
      'salmon',
      'sausage',
      'seafood',
      'shrimp',
      'steak',
      'thigh',
      'tilapia',
      'tuna',
      'turkey',
    ],
    GroceryCategory.pantry: <String>[
      'almond',
      'baking powder',
      'baking soda',
      'barley',
      'bean',
      'beans',
      'bread',
      'broth',
      'brown sugar',
      'can',
      'cereal',
      'chickpea',
      'chili flakes',
      'cinnamon',
      'cocoa',
      'coconut milk',
      'coffee',
      'cornstarch',
      'couscous',
      'cumin',
      'curry',
      'flour',
      'garam masala',
      'honey',
      'jam',
      'ketchup',
      'lentil',
      'maple syrup',
      'mayo',
      'mayonnaise',
      'mustard',
      'noodle',
      'nut',
      'oat',
      'oats',
      'oil',
      'olive oil',
      'oregano',
      'paprika',
      'pasta',
      'peanut butter',
      'quinoa',
      'rice',
      'salt',
      'sauce',
      'sesame',
      'soy sauce',
      'spaghetti',
      'spice',
      'stock',
      'sugar',
      'syrup',
      'tea',
      'thyme',
      'tomato paste',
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

    final List<String> words = normalized.split(' ');

    for (final MapEntry<GroceryCategory, List<String>> entry
        in _keywordMap.entries) {
      for (final String keyword in entry.value) {
        if (normalized == keyword ||
            words.contains(keyword) ||
            (keyword.contains(' ') && normalized.contains(keyword))) {
          return entry.key;
        }
      }
    }

    // Secondary substring check for plurals or compound words like "cherry tomatoes".
    for (final MapEntry<GroceryCategory, List<String>> entry
        in _keywordMap.entries) {
      for (final String keyword in entry.value) {
        if (normalized.contains(keyword)) {
          return entry.key;
        }
      }
    }

    return GroceryCategory.other;
  }
}
