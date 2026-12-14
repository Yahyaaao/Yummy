import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/theme/theme_controller.dart';

// 🌗 Light / Dark mode row with an animated sun ↔ moon switch
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = ThemeController.isDark.value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: ThemeController.toggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                // icon spins + swaps between moon and sun
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween(begin: 0.5, end: 1.0).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    key: ValueKey(dark),
                    color: AppColors.lightGold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    dark ? t.darkMode : t.lightMode,
                    style: GoogleFonts.poppins(
                      color: AppColors.cream,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                _SunMoonSwitch(dark: dark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Pill switch: knob slides left (☀ light) / right (🌙 dark)
class _SunMoonSwitch extends StatelessWidget {
  const _SunMoonSwitch({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ThemeController.toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        width: 58,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: dark ? const Color(0xFF0B0E16) : const Color(0xFFFFE9B8),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          alignment: dark ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.buttonLight, AppColors.buttonMid],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.buttonMid.withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(
              dark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
              size: 14,
              color: AppColors.onGold,
            ),
          ),
        ),
      ),
    );
  }
}
