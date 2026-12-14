import 'package:flutter/material.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';

/// 🍽️ Top of Home: glowing logo + shimmering "GOURMET ELITE" + [trailing]
/// (the menu button).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.glow,
    required this.shimmer,
    required this.trailing,
  });

  final Animation<double> glow; // 0 → 1 → 0 (breathing)
  final Animation<double> shimmer; // 0 → 1 (repeating)
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildLogo(),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildShimmerTitle(),
                  const SizedBox(height: 4),
                  Text(
                    t.appTagline,
                    style: TextStyle(
                      color: const Color(0xFFB8A98A),
                      fontSize: 8,
                      letterSpacing: spaced(2),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 55),
          Padding(padding: const EdgeInsets.only(right: 15), child: trailing),
        ],
      ),
    );
  }

  // Logo with a breathing gold glow
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: glow,
      builder: (context, child) {
        final double t = Curves.easeInOut.transform(glow.value);
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.surface, AppColors.surfaceDark],
            ),
            border: Border.all(color: AppColors.gold, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.15 + 0.35 * t),
                blurRadius: 10 + 14 * t,
                spreadRadius: 1 + 2 * t,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        );
      },
      child: Icon(
        Icons.restaurant_menu_rounded,
        size: 24,
        color: AppColors.lightGold,
      ),
    );
  }

  // App name with a band of light sweeping across
  Widget _buildShimmerTitle() {
    return AnimatedBuilder(
      animation: shimmer,
      builder: (context, child) {
        // moves the light band from left (-0.3) to right (1.3)
        final double p = -0.3 + 1.6 * shimmer.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [AppColors.lightGold, Colors.white, AppColors.lightGold],
            stops: [
              (p - 0.15).clamp(0.0, 1.0),
              p.clamp(0.0, 1.0),
              (p + 0.15).clamp(0.0, 1.0),
            ],
          ).createShader(bounds),
          child: child,
        );
      },
      child: Text(
        'GOURMET ELITE',
        style: TextStyle(
          color: AppColors.lightGold,
          fontSize: 16,
          letterSpacing: 1.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
