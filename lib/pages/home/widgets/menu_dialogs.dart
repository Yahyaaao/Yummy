import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/pages/auth/sign_in_page.dart';
import 'package:gourmet_elite/services/auth_service.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/opening_hours.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';

// Sheets and dialogs opened from the side menu.

/// 🕗 Opening hours of every day (today highlighted).
void showOpeningHoursSheet(BuildContext context) {
  final days = [for (int i = 0; i < 7; i++) OpeningHours.weekdayLong(i)];
  final int today = DateTime.now().weekday - 1;

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: 18),
            Text(
              t.openingHours,
              style: GoogleFonts.playfairDisplay(
                color: AppColors.cream,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.sameHoursNote,
              style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < days.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: i == today
                      ? AppColors.gold.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i == today
                        ? AppColors.gold.withValues(alpha: 0.5)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      i == today ? t.todaySuffix(days[i]) : days[i],
                      style: GoogleFonts.poppins(
                        color: i == today
                            ? AppColors.lightGold
                            : AppColors.cream,
                        fontSize: 14,
                        fontWeight: i == today
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      OpeningHours.label,
                      style: GoogleFonts.poppins(
                        color: i == today
                            ? AppColors.lightGold
                            : AppColors.muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// ℹ️ About the restaurant and the app.
void showAboutAppDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              color: AppColors.lightGold,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              'GOURMET ELITE',
              style: GoogleFonts.poppins(
                color: AppColors.lightGold,
                fontSize: 18,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              t.appTagline,
              style: GoogleFonts.poppins(
                color: const Color(0xFFB8A98A),
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t.aboutText(OpeningHours.label),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: AppColors.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.version('1.0.0'),
              style: GoogleFonts.poppins(
                color: AppColors.muted.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 18),
            GoldButton(
              label: t.close,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      ),
    ),
  );
}

/// 🚪 Asks for confirmation, then goes back to the sign-in page.
void confirmLogout(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      title: Text(
        t.logOutQuestion,
        style: GoogleFonts.playfairDisplay(
          color: AppColors.cream,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        t.cartWillBeCleared,
        style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(
            t.cancel,
            style: GoogleFonts.poppins(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () async {
            // 🔐 sign out of Firebase, then back to the sign-in page,
            // removing every page behind it
            await AuthService.signOut();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SignInPage()),
              (route) => false,
            );
          },
          child: Text(
            t.logOut,
            style: GoogleFonts.poppins(
              color: Colors.redAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
