import 'package:flutter/material.dart';
import 'package:gourmet_elite/pages/home/widgets/menu_panel.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/animations.dart';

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
      barrierLabel: t.closeMenu,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (panelContext, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: MenuPanel(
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
