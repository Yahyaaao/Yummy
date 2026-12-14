import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gourmet_elite/pages/auth/sign_in_page.dart';
import 'package:gourmet_elite/pages/home/home_page.dart';
import 'package:gourmet_elite/services/auth_service.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/services/user_service.dart';

// 🚀 First screen: the logo grows in, the name appears,
// then the app fades into the sign-in page.
//
// Colors are fixed (not AppColors) so it matches the phone's native splash
// (same dark background) in both light and dark mode — no flash.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const Duration showFor = Duration(milliseconds: 2400);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const Color background = Color(0xFF0D0F14);
  static const Color gold = Color(0xFFE5A93C);
  static const Color lightGold = Color(0xFFFFD77A);

  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  // each part animates in its own slice of the 1.6 s
  // logo: stays in the center for a moment, then slides up
  late final Animation<double> moveUp = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.2, 0.6, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> title = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
  );
  late final Animation<double> line = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.6, 1.0, curve: Curves.easeInOut),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(SplashPage.showFor, goToNextPage);
  }

  // already signed in (from last time) => Home, otherwise => Sign In
  Future<void> goToNextPage() async {
    final bool signedIn = AuthService.currentUser != null;
    if (signedIn) await UserService.start();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, animation, secondaryAnimation) =>
            signedIn ? const HomePage() : const SignInPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Center(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // 🍽 logo: starts exactly in the center (same place and size
                // as the phone's splash, so no jump), then slides up
                Transform.translate(
                  offset: Offset(0, -60 * moveUp.value),
                  // Hero => the logo flies to the sign-in page
                  child: Hero(
                    tag: 'app-logo',
                    child: Image.asset(
                      'assets/logo/logo_foreground.png',
                      width: 260,
                      height: 260,
                    ),
                  ),
                ),

                // name appears under the logo while fading in
                Opacity(
                  opacity: title.value,
                  child: Transform.translate(
                    offset: Offset(0, 80 + 20 * (1 - title.value)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'GOURMET ELITE',
                          style: GoogleFonts.playfairDisplay(
                            color: lightGold,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.appTagline,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFB8A98A),
                            fontSize: 11,
                            letterSpacing: spaced(3),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // thin gold line that draws itself from the middle
                        Container(
                          width: 140 * line.value,
                          height: 2,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1),
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                gold,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
