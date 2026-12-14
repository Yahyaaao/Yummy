import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/theme/theme_controller.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/animations.dart';

// 🧩 Pieces shared by the Sign In and Create Account pages,
// so both pages always look the same.

/// 🖼️ Restaurant photo behind the top of the page: fades into the page
/// color, with a soft gold light at the top.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/restaurant1.jpg', fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.70),
                Colors.black.withValues(alpha: 0.45),
                AppColors.midnight,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.75),
              radius: 0.7,
              colors: [
                AppColors.buttonMid.withValues(alpha: 0.22),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 🍽 Logo + "GOURMET ELITE" + ornament + tagline.
/// The logo is a Hero: it flies between the splash, sign in and sign up.
class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key, this.logoSize = 190});

  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // the PNG has empty space around the emblem: crop it visually
        SizedBox(
          width: logoSize * 0.63,
          height: logoSize * 0.55,
          child: OverflowBox(
            maxWidth: logoSize,
            maxHeight: logoSize,
            child: Hero(
              tag: 'app-logo',
              child: Image.asset(
                'assets/logo/logo_foreground.png',
                width: logoSize,
                height: logoSize,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'GOURMET ELITE',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.buttonLight,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 5,
          ),
        ),
        const SizedBox(height: 8),
        const AuthOrnament(width: 150),
        const SizedBox(height: 8),
        Text(
          t.appTagline,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 10,
            letterSpacing: spaced(3.5),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// 🪟 Frosted-glass card (black in dark mode, white in light mode)
/// with a big title and a small subtitle on top.
class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool dark = ThemeController.isDark.value;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? [
                      Colors.black.withValues(alpha: 0.82),
                      Colors.black.withValues(alpha: 0.94),
                    ]
                  : [
                      AppColors.surface.withValues(alpha: 0.82),
                      AppColors.surfaceDark.withValues(alpha: 0.92),
                    ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  // same style as the "GOURMET ELITE" title
                  style: GoogleFonts.playfairDisplay(
                    // white on the black card (dark text on the white one)
                    color: dark ? Colors.white : AppColors.cream,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: spaced(4),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// ── text ── with thin gold lines that fade toward the outside
class AuthDivider extends StatelessWidget {
  const AuthDivider(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    Widget line({required bool toRight}) {
      final colors = [
        AppColors.gold.withValues(alpha: 0.0),
        AppColors.gold.withValues(alpha: 0.6),
      ];
      return Expanded(
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: toRight ? colors.reversed.toList() : colors,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        line(toRight: false),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 12),
          ),
        ),
        line(toRight: true),
      ],
    );
  }
}

/// ─── ◆ ─── small gold divider under the brand name
class AuthOrnament extends StatelessWidget {
  const AuthOrnament({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    Widget line(List<Color> colors) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
      ),
    );

    const Color gold = AppColors.buttonMid;
    return SizedBox(
      width: width,
      child: Row(
        children: [
          line([gold.withValues(alpha: 0), gold]),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Transform.rotate(
              angle: 0.785398, // 45° => a small diamond
              child: Container(width: 6, height: 6, color: gold),
            ),
          ),
          line([gold, gold.withValues(alpha: 0)]),
        ],
      ),
    );
  }
}

/// "Question?  Action" link under the card
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          question,
          style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: GoogleFonts.poppins(
              color: AppColors.lightGold,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Round "G" button with a gold ring, centered
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Tooltip(
        message: t.continueWith('Google'),
        child: PressableScale(
          pressedScale: 0.9,
          child: Material(
            color: AppColors.fieldFill,
            shape: CircleBorder(
              side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Center(
                  child: Text(
                    'G',
                    style: GoogleFonts.poppins(
                      color: AppColors.lightGold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
