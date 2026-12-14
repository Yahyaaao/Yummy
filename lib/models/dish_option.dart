/// 🧀 A size or an extra the customer can choose for a dish.
class DishOption {
  const DishOption(this.name, this.price);

  final String name;
  final double price; // extra cost in DH (0 = free / included)
}
