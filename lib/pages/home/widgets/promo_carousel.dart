import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/promo.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/theme/app_colors.dart';

/// 🎉 Auto-playing special offers with a slow "Ken Burns" zoom.
class PromoCarousel extends StatelessWidget {
  const PromoCarousel({
    super.key,
    required this.promos,
    required this.zoom,
    required this.onOrder,
  });

  final List<Promo> promos;
  final Animation<double> zoom; // 0 → 1 → 0 (breathing)
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        autoPlay: true,
        viewportFraction: 0.92,
        enlargeCenterPage: false,
        autoPlayCurve: Curves.easeInOutCubic,
        autoPlayAnimationDuration: const Duration(milliseconds: 900),
      ),
      items: promos.map(_buildBanner).toList(),
    );
  }

  Widget _buildBanner(Promo promo) {
    // space between the banners (8 px on each side)
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          // fill the whole slide, whatever the text length
          fit: StackFit.expand,
          children: [
            // 1. Background image (slow zoom)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: zoom,
                builder: (context, child) => Transform.scale(
                  scale: 1.0 + 0.07 * Curves.easeInOut.transform(zoom.value),
                  child: child,
                ),
                child: Image.asset(promo.image, fit: BoxFit.cover),
              ),
            ),

            // 2. Dark gradient so the text is readable
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.92),
                      Colors.black.withValues(alpha: 0.6),
                      Colors.black.withValues(alpha: 0.05),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),

            // 3. Texts + button
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 80, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    trMenu(promo.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    trMenu(promo.subtitle),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFF0F0F0),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildOrderButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.buttonLight,
            AppColors.buttonMid,
            AppColors.buttonDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.onGold,
          shadowColor: Colors.transparent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          t.orderNow,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
