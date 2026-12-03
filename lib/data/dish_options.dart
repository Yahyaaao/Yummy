/// 🧀 Sizes and extras the customer can choose for each dish.
/// Prices are added to the dish's base price.
class DishOption {
  const DishOption(this.name, this.price);

  final String name;
  final double price; // extra cost in DH (0 = free)
}

class DishOptions {
  DishOptions._();

  // ── Sizes (the first one is the default) ──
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

  /// Base price of a dish, read from its "149.00 DH" text.
  static double basePrice(Map<String, dynamic> dish) =>
      double.parse((dish['Price'] as String).replaceAll('DH', '').trim());

  /// Price of ONE item in the cart (base + size + extras).
  static double unitPrice(Map<String, dynamic> item) =>
      (item['unitPrice'] as num?)?.toDouble() ?? basePrice(item);

  /// Short text like "Large • Extra cheese, Bacon" (empty if nothing chosen).
  /// The default (first, free) size is not shown.
  static String describe(Map<String, dynamic> item) {
    final String? size = item['size'] as String?;
    final List<String> extras = List<String>.from(item['extras'] ?? const []);
    final String defaultSize = sizesFor(item['categoty'] as String).first.name;

    return [
      if (size != null && size != defaultSize) size,
      if (extras.isNotEmpty) extras.join(', '),
    ].join(' • ');
  }
}
