/// 🍽️ One dish of the menu.
class Dish {
  const Dish({
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.prepMinutes,
    required this.description,
    required this.image,
  });

  final String name;
  final String category; // Italian, Moroccan, American, Asian or Drinks
  final double price; // base price in DH
  final double rating; // 0 – 5
  final int reviews; // number of ratings
  final int prepMinutes; // preparation time
  final String description;
  final String image; // asset path

  /// Shown with a "Popular" badge.
  bool get isPopular => rating >= 4.7;
}
