import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/data/favorites.dart';
import 'package:my_first/pages/login_pages/Connexion.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/theme/theme_controller.dart';
import 'package:my_first/utils/opening_hours.dart';
import 'package:my_first/widgets/animations.dart';
import 'package:my_first/widgets/gold_widgets.dart';

/// ☰ Gold menu button (top right of Home).
/// Opens a side panel that slides in from the right.
class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.cartCount,
    required this.onOpenCart,
    required this.onBookTable,
    required this.onShowFavorites,
  });

  final int cartCount;
  final VoidCallback onOpenCart;
  final VoidCallback onBookTable;
  final VoidCallback onShowFavorites;

  void _openMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close menu',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (panelContext, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: _MenuPanel(
          cartCount: cartCount,
          onOpenCart: onOpenCart,
          onBookTable: onBookTable,
          onShowFavorites: onShowFavorites,
        ),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.88,
      child: Container(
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
              color: AppColors.gold.withValues(alpha: 0.2),
              blurRadius: 15,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openMenu(context),
            child: Center(
              child: Icon(Icons.menu, color: AppColors.lightGold, size: 25),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────── side panel ─────────────

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.cartCount,
    required this.onOpenCart,
    required this.onBookTable,
    required this.onShowFavorites,
  });

  final int cartCount;
  final VoidCallback onOpenCart;
  final VoidCallback onBookTable;
  final VoidCallback onShowFavorites;

  // close the panel first, then run the action
  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width * 0.82;

    final items = <Widget>[
      const _ThemeToggle(),
      _MenuItem(
        icon: Icons.shopping_bag_outlined,
        label: 'My Cart',
        badge: cartCount > 0 ? '$cartCount' : null,
        onTap: () => _closeThen(context, onOpenCart),
      ),
      _MenuItem(
        icon: Icons.event_seat_outlined,
        label: 'Book a Table',
        onTap: () => _closeThen(context, onBookTable),
      ),
      _MenuItem(
        icon: Icons.favorite_border_rounded,
        label: 'My Favorites',
        badge: Favorites.count > 0 ? '${Favorites.count}' : null,
        onTap: () => _closeThen(context, onShowFavorites),
      ),
      _MenuItem(
        icon: Icons.schedule_rounded,
        label: 'Opening Hours',
        onTap: () => _showOpeningHours(context),
      ),
      _MenuItem(
        icon: Icons.info_outline_rounded,
        label: 'About Gourmet Elite',
        onTap: () => _showAbout(context),
      ),
    ];

    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surface, AppColors.midnight],
          ),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(28),
          ),
          border: Border(
            left: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 22),
                const FadeSlideIn(
                  delayMs: 80,
                  offset: Offset(40, 0),
                  child: _OpenStatusCard(),
                ),
                const SizedBox(height: 22),

                // menu items slide in one after another
                for (int i = 0; i < items.length; i++)
                  FadeSlideIn(
                    delayMs: 140 + i * 60,
                    offset: const Offset(40, 0),
                    child: items[i],
                  ),

                const Spacer(),
                FadeSlideIn(
                  delayMs: 420,
                  offset: const Offset(40, 0),
                  child: _MenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Log Out',
                    danger: true,
                    onTap: () => _confirmLogout(context),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Gourmet Elite • v1.0.0',
                    style: GoogleFonts.poppins(
                      color: AppColors.muted.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.buttonLight, AppColors.buttonMid],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.35),
                blurRadius: 14,
              ),
            ],
          ),
          child: const Icon(
            Icons.person_rounded,
            color: AppColors.onGold,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.cream,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Gourmet Elite member',
                style: GoogleFonts.poppins(
                  color: AppColors.lightGold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close_rounded, color: AppColors.muted),
        ),
      ],
    );
  }

  void _showOpeningHours(BuildContext context) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
              Container(
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Opening Hours',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.cream,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Delivery and reservations follow the same hours.',
                style: GoogleFonts.poppins(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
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
                        i == today ? '${days[i]} (today)' : days[i],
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

  void _showAbout(BuildContext context) {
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
                'FINE DINING EXPERIENCE',
                style: GoogleFonts.poppins(
                  color: const Color(0xFFB8A98A),
                  fontSize: 9,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Moroccan, Italian, American and Asian cuisine. '
                'Order for home delivery or reserve your table, '
                'every day from ${OpeningHours.label}.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0',
                style: GoogleFonts.poppins(
                  color: AppColors.muted.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 18),
              GoldButton(
                label: 'Close',
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        title: Text(
          'Log out?',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.cream,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Your cart will be cleared.',
          style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.muted),
            ),
          ),
          TextButton(
            onPressed: () {
              // back to the sign-in page, removing every page behind it
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ConnexionPage()),
                (route) => false,
              );
            },
            child: Text(
              'Log Out',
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
}

// 🟢 "Open now" / 🔴 "Closed" card, based on the real current time
class _OpenStatusCard extends StatelessWidget {
  const _OpenStatusCard();

  @override
  Widget build(BuildContext context) {
    final bool isOpen = OpeningHours.isWithinHours(TimeOfDay.now());
    final Color dot = isOpen
        ? const Color(0xFF4CD08A)
        : const Color(0xFFFF6B6B);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dot.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dot.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          _PulsingDot(color: dot),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'Open now' : 'Closed now',
                  style: GoogleFonts.poppins(
                    color: AppColors.cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isOpen
                      ? 'Closes at ${OpeningHours.closeTime} • delivery & tables available'
                      : 'Opens at ${OpeningHours.openTime} • you can still order for later',
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});
  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.6),
              blurRadius: 4 + 8 * _controller.value,
              spreadRadius: 1 + 2 * _controller.value,
            ),
          ],
        ),
      ),
    );
  }
}

// 🌗 Light / Dark mode row with an animated sun ↔ moon switch
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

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
                    dark ? 'Dark Mode' : 'Light Mode',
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

// One row of the menu
class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color color = danger ? Colors.redAccent : AppColors.cream;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: danger
                    ? Colors.redAccent.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: danger ? Colors.redAccent : AppColors.lightGold,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge!,
                      style: GoogleFonts.poppins(
                        color: AppColors.onGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (!danger) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted.withValues(alpha: 0.6),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
