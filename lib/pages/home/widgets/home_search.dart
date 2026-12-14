import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/format.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/animations.dart';

/// 🔍 Search field with a gold glow and a ✕ clear button.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged; // typing => suggestions
  final ValueChanged<String> onSubmitted; // keyboard "search" => filter grid
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          cursorColor: AppColors.lightGold,
          style: TextStyle(
            color: AppColors.cream,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: t.searchHint,
            hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.lightGold,
              size: 25,
            ),
            // ✕ only when there is text
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    onPressed: onClear,
                    icon: Icon(Icons.close_rounded, color: AppColors.muted),
                  ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AppColors.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AppColors.lightGold, width: 1.8),
            ),
          ),
        ),
      ),
    );
  }
}

/// 📋 Menu suggestions under the search bar (expands / collapses smoothly).
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({
    super.key,
    required this.query,
    required this.suggestions,
    required this.onSelect,
  });

  final String query; // what the user typed
  final List<Dish> suggestions;
  final ValueChanged<Dish> onSelect;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: query.trim().isEmpty
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: suggestions.isEmpty
                  ? _buildNoMatch()
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) => FadeSlideIn(
                        key: ValueKey(suggestions[index].name),
                        delayMs: index * 40,
                        offset: const Offset(-24, 0),
                        child: _buildTile(suggestions[index]),
                      ),
                    ),
            ),
    );
  }

  Widget _buildNoMatch() {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(Icons.search_off_rounded, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.noDishCalled(query.trim()),
              style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(Dish dish) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          dish.image,
          width: 46,
          height: 46,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        trMenu(dish.name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          color: AppColors.cream,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        trMenu(dish.category),
        style: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
      trailing: Text(
        formatPrice(dish.price),
        style: GoogleFonts.poppins(
          color: AppColors.lightGold,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      onTap: () => onSelect(dish),
    );
  }
}
