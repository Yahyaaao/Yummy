import 'package:flutter/material.dart';
import 'package:gourmet_elite/theme/theme_controller.dart';

// 🎨 Gourmet Elite palette — every color has a dark and a light version.
// The names stay the same in both modes (e.g. "midnight" = page background,
// "cream" = main text), so the pages don't need to know which mode is on.
class AppColors {
  AppColors._();

  static bool get _dark => ThemeController.isDark.value;

  static Color get midnight =>
      _dark ? const Color(0xFF0D0F14) : const Color(0xFFF7F3EA); // background
  static Color get surface =>
      _dark ? const Color(0xFF1B2433) : const Color(0xFFFFFFFF); // cards
  static Color get surfaceDark =>
      _dark ? const Color(0xFF131A26) : const Color(0xFFF1EADB); // card end
  static Color get fieldFill =>
      _dark ? const Color(0xFF111722) : const Color(0xFFF5F0E6); // inputs
  static Color get gold =>
      _dark ? const Color(0xFFE5A93C) : const Color(0xFFD4962E); // accents
  static Color get darkGold =>
      _dark ? const Color(0xFFC58B2A) : const Color(0xFFB37B1F);
  static Color get lightGold =>
      _dark ? const Color(0xFFFFD77A) : const Color(0xFFA8721A); // gold text
  static Color get cream =>
      _dark ? const Color(0xFFF8F4EA) : const Color(0xFF1E2430); // main text
  static Color get muted =>
      _dark ? const Color(0xFFA9B2C0) : const Color(0xFF6B7280); // 2nd text
  static Color get border =>
      _dark ? const Color(0xFF2F3B4F) : const Color(0xFFE4D9C3);

  // Gradient of the gold buttons (bright in both modes)
  static const Color buttonLight = Color(0xFFFFD77A);
  static const Color buttonMid = Color(0xFFE5A93C);
  static const Color buttonDark = Color(0xFFC58B2A);

  // Text / icons drawn ON gold (always dark, so it stays readable)
  static const Color onGold = Color(0xFF0D0F14);
}
