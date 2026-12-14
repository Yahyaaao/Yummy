import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/models/dish_option.dart';

/// 🛒 One line of the cart: a dish + chosen size/extras + quantity.
class CartItem {
  CartItem({
    required this.dish,
    required this.size,
    this.extras = const [],
    this.quantity = 1,
    this.note = '',
  });

  final Dish dish;
  final DishOption size;
  final List<DishOption> extras;
  int quantity;
  final String note; // note for the kitchen

  /// Price of ONE item (base + size + extras).
  double get unitPrice =>
      dish.price + size.price + extras.fold(0.0, (sum, e) => sum + e.price);

  double get totalPrice => unitPrice * quantity;

  /// Same dish with the same options and note => same cart line.
  String get key =>
      '${dish.name}|${size.name}|${extras.map((e) => e.name).join(',')}|$note';

  /// Short text like `Large • Bacon • "No onion"` (empty if nothing chosen).
  /// The included (free) size is not shown.
  String get optionsLabel => [
    if (size.price > 0) trMenu(size.name),
    if (extras.isNotEmpty) extras.map((e) => trMenu(e.name)).join(', '),
    if (note.isNotEmpty) '"$note"',
  ].join(' • ');
}
