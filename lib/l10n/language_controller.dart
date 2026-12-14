import 'package:flutter/material.dart';
import 'package:gourmet_elite/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🌍 English / Français / العربية for the whole app.
///
/// main.dart listens to [locale] and redraws every screen when it changes
/// (Arabic also flips the layout right-to-left). The choice is remembered.
class LanguageController {
  LanguageController._();

  static const List<Locale> supported = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  static final ValueNotifier<Locale> locale = ValueNotifier(supported.first);

  static const String _key = 'language';

  /// 🇺🇸 English • 🇫🇷 Français • 🇲🇦 العربية
  static String flagOf(Locale locale) => switch (locale.languageCode) {
    'fr' => '🇫🇷',
    'ar' => '🇲🇦',
    _ => '🇺🇸',
  };

  static bool get isArabic => locale.value.languageCode == 'ar';

  /// Saved choice, else the phone's language (if we have it), else English.
  static Future<void> load() async {
    String? code;
    try {
      code = (await SharedPreferences.getInstance()).getString(_key);
    } catch (_) {}
    code ??= WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    locale.value = supported.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => supported.first,
    );
  }

  static Future<void> change(Locale newLocale) async {
    locale.value = newLocale;
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        newLocale.languageCode,
      );
    } catch (_) {}
  }
}

/// The texts of the current language, usable anywhere (even without a
/// BuildContext):   Text(t.signIn)
AppLocalizations get t =>
    lookupAppLocalizations(LanguageController.locale.value);

/// Letter spacing looks nice on Latin capitals but breaks Arabic letters
/// apart, so it is turned off in Arabic.
double spaced(double value) => LanguageController.isArabic ? 0 : value;
