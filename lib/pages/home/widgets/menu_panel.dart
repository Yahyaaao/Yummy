import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/widgets/language_picker.dart';
import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/pages/home/widgets/menu_dialogs.dart';
import 'package:gourmet_elite/pages/home/widgets/theme_toggle.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/opening_hours.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/pages/order/orders_page.dart';

/// ☰ Side panel opened by the menu button: profile header, open/closed
/// status, theme switch, shortcuts and log out.
class MenuPanel extends StatelessWidget {
  const MenuPanel({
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

  // close the panel first, then run the action
  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width * 0.82;

    final items = <Widget>[
      const ThemeToggle(),
      _MenuItem(
        icon: Icons.shopping_bag_outlined,
        label: t.myCart,
        badge: cartCount > 0 ? '$cartCount' : null,
        onTap: () => _closeThen(context, onOpenCart),
      ),
      _MenuItem(
        icon: Icons.receipt_long_outlined,
        label: t.myOrders,
        onTap: () {
          final navigator = Navigator.of(context);
          navigator.pop(); // close the menu
          navigator.push(MaterialPageRoute(builder: (_) => const OrdersPage()));
        },
      ),
      _MenuItem(
        icon: Icons.event_seat_outlined,
        label: t.bookATable,
        onTap: () => _closeThen(context, onBookTable),
      ),
      _MenuItem(
        icon: Icons.favorite_border_rounded,
        label: t.myFavorites,
        badge: Favorites.count > 0 ? '${Favorites.count}' : null,
        onTap: () => _closeThen(context, onShowFavorites),
      ),
      _MenuItem(
        icon: Icons.schedule_rounded,
        label: t.openingHours,
        onTap: () => showOpeningHoursSheet(context),
      ),
      _MenuItem(
        icon: Icons.language_rounded,
        label: t.language,
        badge: LanguageController.flagOf(LanguageController.locale.value),
        onTap: () => showLanguageSheet(context),
      ),
      _MenuItem(
        icon: Icons.info_outline_rounded,
        label: t.aboutApp,
        onTap: () => showAboutAppDialog(context),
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
                    label: t.logOut,
                    danger: true,
                    onTap: () => confirmLogout(context),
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
                t.welcomeBackShort,
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.cream,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                t.memberLabel,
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
                  isOpen ? t.openNow : t.closedNow,
                  style: GoogleFonts.poppins(
                    color: AppColors.cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isOpen
                      ? t.closesAt(OpeningHours.closeTime)
                      : t.opensAt(OpeningHours.openTime),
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
