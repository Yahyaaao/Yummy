import 'package:flutter/material.dart';
import 'package:gourmet_elite/data/favorites.dart';

/// ♡ / ❤️ button that "pops" when tapped. Works anywhere (cards, sheets):
/// every heart for the same dish updates together.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.dishName, this.size = 34});

  final String dishName;
  final double size;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  static const Color heartRed = Color(0xFFFF4D67);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  // 1 → 1.4 → 0.9 → 1 : a little bounce
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    Favorites.toggle(widget.dishName);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: Favorites.names,
      builder: (context, names, _) {
        final bool isFav = names.contains(widget.dishName);

        return GestureDetector(
          onTap: _onTap,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.45),
                border: Border.all(
                  color: isFav
                      ? heartRed.withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? heartRed : Colors.white,
                size: widget.size * 0.55,
              ),
            ),
          ),
        );
      },
    );
  }
}
