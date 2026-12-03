import 'package:flutter/material.dart';

/// 🌗 Light / dark mode switch for the whole app.
///
/// main.dart listens to [isDark] and redraws every screen when it changes,
/// so open pages, the cart and the menu keep their state.
class ThemeController {
  ThemeController._();

  static final ValueNotifier<bool> isDark = ValueNotifier<bool>(true);

  static void toggle() => isDark.value = !isDark.value;
}
