import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'l10n/language_controller.dart';
import 'pages/splash/splash_page.dart';
import 'theme/app_colors.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _setUpFonts();
  // 🔥 connect to Firebase (Auth + Firestore) before showing anything
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // 🌍 saved language + day/month names in every language
  await LanguageController.load();
  await initializeDateFormatting();
  runApp(const MyFirst());
}

/// Fonts are in assets/fonts, so they also work without internet.
/// Their licenses must ship with the app.
void _setUpFonts() {
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Poppins', 'PlayfairDisplay']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}

class MyFirst extends StatefulWidget {
  const MyFirst({super.key});

  @override
  State<MyFirst> createState() => _MyFirstState();
}

class _MyFirstState extends State<MyFirst> {
  @override
  void initState() {
    super.initState();
    ThemeController.isDark.addListener(_redrawEverything);
    LanguageController.locale.addListener(_redrawEverything);
  }

  @override
  void dispose() {
    ThemeController.isDark.removeListener(_redrawEverything);
    LanguageController.locale.removeListener(_redrawEverything);
    super.dispose();
  }

  // Redraw EVERY widget (pages, dialogs, menu) with the new colors or
  // language, without recreating them — so nothing loses its state.
  void _redrawEverything() {
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = ThemeController.isDark.value;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // 🌍 language: Arabic also turns the layout right-to-left
      locale: LanguageController.locale.value,
      supportedLocales: LanguageController.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // default Flutter widgets (dialogs, switches, snackbars...) follow too
      theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: AppColors.midnight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.buttonMid,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
      ),
      home: const SplashPage(),
    );
  }
}
