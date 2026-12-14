import 'package:gourmet_elite/models/dish_option.dart';

/// 🧀 Sizes and extras the customer can choose, per category.
/// Prices are added to the dish's base price.
class DishOptions {
  DishOptions._();

  // ── Sizes (the first one is the default, included in the price) ──
  static const List<DishOption> _foodSizes = [
    DishOption('Regular', 0),
    DishOption('Large', 25),
  ];
  static const List<DishOption> _drinkSizes = [
    DishOption('Small', 0),
    DishOption('Medium', 5),
    DishOption('Large', 10),
  ];

  // ── Extras per category ──
  static const Map<String, List<DishOption>> _extras = {
    'Italian': [
      DishOption('Extra cheese', 15),
      DishOption('Mushrooms', 10),
      DishOption('Olives', 8),
      DishOption('Spicy oil', 5),
    ],
    'Moroccan': [
      DishOption('Extra bread', 5),
      DishOption('Extra olives', 8),
      DishOption('Preserved lemon', 6),
      DishOption('Harissa', 5),
    ],
    'American': [
      DishOption('Extra cheese', 12),
      DishOption('Bacon', 18),
      DishOption('Side of fries', 20),
      DishOption('Extra sauce', 6),
    ],
    'Asian': [
      DishOption('Extra wasabi', 5),
      DishOption('Extra ginger', 5),
      DishOption('Spicy mayo', 8),
      DishOption('Extra soy sauce', 3),
    ],
    'Drinks': [
      DishOption('Extra ice', 0),
      DishOption('Whipped cream', 7),
      DishOption('Extra shot', 10),
      DishOption('Sugar-free', 0),
    ],
  };

  static List<DishOption> sizesFor(String category) =>
      category == 'Drinks' ? _drinkSizes : _foodSizes;

  static List<DishOption> extrasFor(String category) =>
      _extras[category] ?? const [];
}
