import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/data/dish_options.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/widgets/favorite_button.dart';
import 'package:my_first/widgets/gold_widgets.dart';

/// 🍽️ Bottom sheet to customize a dish: size, extras, quantity.
/// Returns the cart item to add, or null if the user closed the sheet.
Future<Map<String, dynamic>?> showDishSheet(
  BuildContext context,
  Map<String, dynamic> dish,
) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (_) => _DishSheet(dish: dish),
  );
}

class _DishSheet extends StatefulWidget {
  const _DishSheet({required this.dish});
  final Map<String, dynamic> dish;

  @override
  State<_DishSheet> createState() => _DishSheetState();
}

class _DishSheetState extends State<_DishSheet> {
  late final String category = widget.dish['categoty'] as String;
  late final List<DishOption> sizes = DishOptions.sizesFor(category);
  late final List<DishOption> extras = DishOptions.extrasFor(category);
  late final double basePrice = DishOptions.basePrice(widget.dish);

  late DishOption selectedSize = sizes.first;
  final Set<DishOption> selectedExtras = {};
  int quantity = 1;

  double get unitPrice =>
      basePrice +
      selectedSize.price +
      selectedExtras.fold(0.0, (sum, e) => sum + e.price);

  double get total => unitPrice * quantity;

  static String priceText(double p) =>
      p == 0 ? 'Free' : '+${p.toStringAsFixed(0)} DH';

  void addToCart() {
    // keep extras in menu order so "A, B" and "B, A" are the same item
    final List<String> extraNames = extras
        .where(selectedExtras.contains)
        .map((e) => e.name)
        .toList();

    Navigator.pop(context, {
      ...widget.dish,
      'quantity': quantity,
      'size': selectedSize.name,
      'extras': extraNames,
      'unitPrice': unitPrice,
      // same dish + same options => same cart line
      'cartKey':
          '${widget.dish['name']}|${selectedSize.name}|${extraNames.join(',')}',
    });
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── scrollable content ──
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // IMAGE + favorite + close
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.88, end: 1.0),
                      duration: const Duration(milliseconds: 550),
                      curve: Curves.easeOutBack,
                      builder: (context, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              dish['image'] as String,
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: FavoriteButton(
                              dishName: dish['name'] as String,
                              size: 40,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                              ),
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // NAME + CATEGORY + RATING
                    Text(
                      dish['name'] as String,
                      style: GoogleFonts.playfairDisplay(
                        color: AppColors.cream,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          category,
                          style: GoogleFonts.poppins(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.lightGold,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          dish['rating'] as String,
                          style: GoogleFonts.poppins(
                            color: AppColors.cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          dish['Price'] as String,
                          style: GoogleFonts.poppins(
                            color: AppColors.lightGold,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // SIZE
                    _sectionTitle('Size', 'Choose 1'),
                    Row(
                      children: [
                        for (final size in sizes) ...[
                          Expanded(child: _sizeChip(size)),
                          if (size != sizes.last) const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 22),

                    // EXTRAS
                    if (extras.isNotEmpty) ...[
                      _sectionTitle('Extras', 'Optional'),
                      for (final extra in extras) _extraRow(extra),
                      const SizedBox(height: 8),
                    ],

                    // QUANTITY
                    Row(
                      children: [
                        Text(
                          'Quantity',
                          style: GoogleFonts.poppins(
                            color: AppColors.cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        QuantityStepper(
                          value: quantity,
                          onChanged: (q) => setState(() => quantity = q),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── fixed bottom: ADD TO CART with live total ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: GoldButton(
                label: 'Add to cart • ${total.toStringAsFixed(2)} DH',
                icon: Icons.shopping_bag_outlined,
                onPressed: addToCart,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: AppColors.cream,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              hint,
              style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sizeChip(DishOption size) {
    final bool selected = size == selectedSize;

    return GestureDetector(
      onTap: () => setState(() => selectedSize = size),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.15)
              : AppColors.fieldFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.lightGold : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              size.name,
              style: GoogleFonts.poppins(
                color: selected ? AppColors.lightGold : AppColors.cream,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              size.price == 0 ? 'Included' : priceText(size.price),
              style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _extraRow(DishOption extra) {
    final bool selected = selectedExtras.contains(extra);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() {
            if (!selectedExtras.remove(extra)) selectedExtras.add(extra);
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.lightGold : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                // animated check box
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: selected ? AppColors.gold : AppColors.muted,
                      width: 1.5,
                    ),
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.onGold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    extra.name,
                    style: GoogleFonts.poppins(
                      color: AppColors.cream,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  priceText(extra.price),
                  style: GoogleFonts.poppins(
                    color: selected ? AppColors.lightGold : AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
