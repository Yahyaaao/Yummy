import 'package:flutter/material.dart';
import 'pages/login_pages/Connexion.dart';
import 'theme/app_colors.dart';
import 'theme/theme_controller.dart';

void main() {
  runApp(const MyFirst());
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
    ThemeController.isDark.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    ThemeController.isDark.removeListener(_onThemeChanged);
    super.dispose();
  }

  // Redraw EVERY widget (pages, dialogs, menu) with the new colors,
  // without recreating them — so nothing loses its state.
  void _onThemeChanged() {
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
      // default Flutter widgets (dialogs, switches, snackbars...) follow too
      theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: AppColors.midnight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.buttonMid,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
      ),
      home: const ConnexionPage(),
    );
  }
}
