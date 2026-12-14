import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/data/dish_options.dart';
import 'package:gourmet_elite/data/menu_data.dart';
import 'package:gourmet_elite/models/cart_item.dart';
import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/models/dish_option.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/format.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/widgets/favorite_button.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';

/// Hero tag shared by the dish photo on Home and on this page.
String dishHeroTag(Dish dish) => 'dish-image-${dish.name}';

/// 🍽️ Opens the dish page. Returns the [CartItem] to add,
/// or null if the user went back without adding.
Future<CartItem?> openDishDetails(BuildContext context, Dish dish) {
  return Navigator.push<CartItem>(
    context,
    MaterialPageRoute(builder: (_) => DishDetailsPage(dish: dish)),
  );
}

/// Full dish page: big photo, info, size, extras, kitchen note,
/// more dishes of the same cuisine, and quantity + add button.
class DishDetailsPage extends StatefulWidget {
  const DishDetailsPage({super.key, required this.dish});
  final Dish dish;

  @override
  State<DishDetailsPage> createState() => _DishDetailsPageState();
}

class _DishDetailsPageState extends State<DishDetailsPage> {
  late final List<DishOption> sizes = DishOptions.sizesFor(
    widget.dish.category,
  );
  late final List<DishOption> extras = DishOptions.extrasFor(
    widget.dish.category,
  );
  late final List<Dish> related = menuDishes
      .where((d) => d.category == widget.dish.category && d != widget.dish)
      .toList();

  late DishOption selectedSize = sizes.first;
  final Set<DishOption> selectedExtras = {};
  final TextEditingController noteController = TextEditingController();
  int quantity = 1;

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  // the item as currently configured (used for the live price)
  CartItem get item => CartItem(
    dish: widget.dish,
    size: selectedSize,
    // keep menu order so "A, B" and "B, A" are the same cart line
    extras: extras.where(selectedExtras.contains).toList(),
    quantity: quantity,
    note: noteController.text.trim(),
  );

  static String extraPrice(double p) =>
      p == 0 ? t.free : '+${p.toStringAsFixed(0)} DH';

  // Open another dish; if it gets added, close this page with it too
  Future<void> openRelated(Dish dish) async {
    final CartItem? added = await openDishDetails(context, dish);
    if (added != null && mounted) Navigator.pop(context, added);
  }

  @override
  Widget build(BuildContext context) {
    final Dish dish = widget.dish;

    return Scaffold(
      backgroundColor: AppColors.midnight,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildPhoto(dish),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideIn(child: _buildInfo(dish)),
                  const SizedBox(height: 26),

                  // SIZE
                  FadeSlideIn(
                    delayMs: 80,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(t.size, t.chooseOne),
                        Row(
                          children: [
                            for (final size in sizes) ...[
                              Expanded(child: _sizeChip(size)),
                              if (size != sizes.last) const SizedBox(width: 10),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // EXTRAS
                  if (extras.isNotEmpty) ...[
                    FadeSlideIn(
                      delayMs: 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(t.extras, t.optional),
                          for (final extra in extras) _extraRow(extra),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // NOTE FOR THE KITCHEN
                  FadeSlideIn(
                    delayMs: 200,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(t.noteForKitchen, t.optional),
                        GoldTextField(
                          controller: noteController,
                          hint: t.noteHint,
                          icon: Icons.edit_note_rounded,
                          textInputAction: TextInputAction.done,
                        ),
                      ],
                    ),
                  ),

                  // MORE FROM THE SAME CUISINE
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    FadeSlideIn(
                      delayMs: 260,
                      child: _buildRelated(dish.category),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // Big photo that zooms when you pull down and collapses when you scroll
  Widget _buildPhoto(Dish dish) {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.surfaceDark,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton(
          onPressed: () => Navigator.pop(context),
          style: IconButton.styleFrom(backgroundColor: Colors.black45),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: FavoriteButton(dishName: dish.name, size: 40),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: dishHeroTag(dish),
              child: Image.asset(dish.image, fit: BoxFit.cover),
            ),
            // dark fade at the bottom so the page blends in
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.55, 1],
                  colors: [
                    Colors.transparent,
                    AppColors.midnight.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 16,
              child: _pill(Icons.star_rounded, dish.rating.toStringAsFixed(1)),
            ),
          ],
        ),
      ),
    );
  }

  // Small gold pill: "★ 4.8" or "★ Popular"
  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.buttonLight, AppColors.buttonMid],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.onGold),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: AppColors.onGold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Badge, name, price, rating, cuisine + time, description
  Widget _buildInfo(Dish dish) {
    final TextStyle mutedStyle = GoogleFonts.poppins(
      color: AppColors.muted,
      fontSize: 13,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dish.isPopular) ...[
          _pill(Icons.local_fire_department_rounded, t.popular),
          const SizedBox(height: 10),
        ],
        Text(
          trMenu(dish.name),
          style: GoogleFonts.playfairDisplay(
            color: AppColors.cream,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          formatPrice(dish.price),
          style: GoogleFonts.poppins(
            color: AppColors.lightGold,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.star_rounded, size: 18, color: AppColors.lightGold),
            const SizedBox(width: 4),
            Text(
              t.ratings(dish.rating.toStringAsFixed(1), dish.reviews),
              style: GoogleFonts.poppins(
                color: AppColors.cream,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.restaurant_rounded, size: 15, color: AppColors.muted),
            const SizedBox(width: 5),
            Text(trMenu(dish.category), style: mutedStyle),
            const SizedBox(width: 14),
            Icon(Icons.schedule_rounded, size: 15, color: AppColors.muted),
            const SizedBox(width: 5),
            Text(t.minutes(dish.prepMinutes), style: mutedStyle),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          trMenu(dish.description),
          style: GoogleFonts.poppins(
            color: AppColors.cream.withValues(alpha: 0.85),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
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
              fontSize: 16,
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
              trMenu(size.name),
              style: GoogleFonts.poppins(
                color: selected ? AppColors.lightGold : AppColors.cream,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              size.price == 0 ? t.included : extraPrice(size.price),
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
                    trMenu(extra.name),
                    style: GoogleFonts.poppins(
                      color: AppColors.cream,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  extraPrice(extra.price),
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

  // "More from Italian" — horizontal list of the same cuisine
  Widget _buildRelated(String category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.moreFrom(trMenu(category)),
          style: GoogleFonts.poppins(
            color: AppColors.cream,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: related.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final Dish d = related[index];
              return PressableScale(
                child: GestureDetector(
                  onTap: () => openRelated(d),
                  child: SizedBox(
                    width: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            d.image,
                            width: 140,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          trMenu(d.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: AppColors.cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          formatPrice(d.price),
                          style: GoogleFonts.poppins(
                            color: AppColors.lightGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Fixed bottom: − 2 +  [ Add 2 · 240.00 DH → ]
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border(
          top: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            QuantityStepper(
              value: quantity,
              onChanged: (q) => setState(() => quantity = q),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GoldButton(
                label: t.addToCart(quantity, formatPrice(item.totalPrice)),
                icon: Icons.shopping_bag_outlined,
                onPressed: () => Navigator.pop(context, item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
