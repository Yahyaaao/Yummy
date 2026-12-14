import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/pages/dish/dish_details_page.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/format.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/widgets/favorite_button.dart';

/// 🍽️ One dish in the Home grid. Slides + fades in, staggered by [index].
class DishCard extends StatelessWidget {
  const DishCard({
    super.key,
    required this.dish,
    required this.index,
    required this.onTap,
  });

  final Dish dish;
  final int index; // position in the grid (for the stagger)
  final VoidCallback onTap; // opens the dish page (card or "+")

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      // stagger (capped so long lists don't wait forever)
      duration: Duration(milliseconds: 500 + (index < 8 ? index : 8) * 90),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 40 * (1 - value)),
          child: Transform.scale(scale: 0.9 + 0.1 * value, child: child),
        ),
      ),
      child: GestureDetector(onTap: onTap, child: _buildCard()),
    );
  }

  Widget _buildCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.surface, AppColors.surfaceDark],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. IMAGE + ❤️
          SizedBox(
            height: 135,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: dishHeroTag(dish),
                  child: Image.asset(dish.image, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(dishName: dish.name),
                ),
              ],
            ),
          ),

          // 2. NAME
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Text(
              trMenu(dish.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: AppColors.cream,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // 3. CATEGORY
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
            child: Text(
              trMenu(dish.category),
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // 4. RATING
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Icon(Icons.star_rounded, size: 16, color: AppColors.lightGold),
                const SizedBox(width: 3),
                Text(
                  dish.rating.toStringAsFixed(1),
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),

          // 5. PRICE + "+" BUTTON
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formatPrice(dish.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColors.lightGold,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                _buildAddButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Gold "+" that squishes when pressed
  Widget _buildAddButton() {
    return PressableScale(
      pressedScale: 0.82,
      child: Container(
        width: 37,
        height: 37,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE6A3), Color(0xFFE5A93C), Color(0xFFC58B2A)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFFE6A3).withValues(alpha: 0.6),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE5A93C).withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: const Center(
              child: Icon(Icons.add_rounded, color: AppColors.onGold, size: 27),
            ),
          ),
        ),
      ),
    );
  }
}
