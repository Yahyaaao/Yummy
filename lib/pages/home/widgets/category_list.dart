import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/theme/app_colors.dart';

/// Values used for the two special categories.
const String allCategory = 'N';
const String favoritesCategory = 'Favorites';

/// 📂 Horizontal row of round category bubbles.
class CategoryList extends StatelessWidget {
  const CategoryList({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  // (value, label, icon or image)
  static const List<(String, String, IconData?, String?)> _categories = [
    (allCategory, 'View All', Icons.grid_view_rounded, null),
    (favoritesCategory, 'Favorites', Icons.favorite_rounded, null),
    ('Italian', 'Italian', null, 'assets/images/pizza_slice.png'),
    ('Moroccan', 'Moroccan', null, 'assets/images/tagine.png'),
    ('American', 'American', null, 'assets/images/American/Cheeseburger.jpg'),
    ('Asian', 'Asian', null, 'assets/images/sushi_without.png'),
    ('Drinks', 'Drinks', null, 'assets/images/Drinks/drink_without.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 6, // room for the selected bubble to grow
      ),
      child: Row(
        children: [
          for (final (value, label, icon, image) in _categories) ...[
            _CategoryBubble(
              // translated name of the category
              label: switch (value) {
                allCategory => t.viewAll,
                favoritesCategory => t.favorites,
                _ => trMenu(label),
              },
              icon: icon,
              image: image,
              selected: selected == value,
              onTap: () => onSelected(value),
            ),
            if (value != _categories.last.$1) const SizedBox(width: 25),
          ],
        ],
      ),
    );
  }
}

// One bubble: grows, glows and turns gold when selected
class _CategoryBubble extends StatelessWidget {
  const _CategoryBubble({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.image,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? image;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedScale(
          scale: selected ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(50),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.lightGold
                      : AppColors.gold.withValues(alpha: 0.6),
                  width: selected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(
                      alpha: selected ? 0.45 : 0.0,
                    ),
                    blurRadius: selected ? 16 : 0,
                    spreadRadius: selected ? 1 : 0,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 27,
                backgroundColor: image == null
                    ? AppColors.surface
                    : AppColors.midnight,
                backgroundImage: image == null ? null : AssetImage(image!),
                child: icon == null
                    ? null
                    : Icon(icon, color: AppColors.lightGold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: GoogleFonts.poppins(
            color: selected ? AppColors.lightGold : AppColors.cream,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          child: Text(label),
        ),
      ],
    );
  }
}
