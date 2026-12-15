import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/pages/auth/sign_up_page.dart';
import 'package:gourmet_elite/pages/auth/widgets/auth_widgets.dart';
import 'package:gourmet_elite/pages/home/home_page.dart';
import 'package:gourmet_elite/services/auth_service.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';
import 'package:gourmet_elite/widgets/language_picker.dart';

/// 🔐 Sign-in page (first screen of the app).
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final resetEmailController = TextEditingController();
  final passwordFocus = FocusNode();
  final formKey = GlobalKey<FormState>();

  bool showPassword = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    resetEmailController.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  // 🔐 SIGN IN with Firebase, then go to Home without a way back
  Future<void> signIn() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      await AuthService.signIn(
        emailController.text.trim(),
        passwordController.text,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showErrorSnack(context, AuthService.messageFor(e));
      return;
    }
    if (!mounted) return;
    setState(() => isLoading = false);
    openHome();
  }

  // go to Home without a way back
  void openHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  // Google: account picker, then Home
  Future<void> signInWithGoogle() async {
    if (isLoading) return;
    setState(() => isLoading = true);
    try {
      final bool signedIn = await AuthService.signInWithGoogle();
      if (!mounted) return;
      setState(() => isLoading = false);
      if (signedIn) openHome();
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showErrorSnack(context, AuthService.messageFor(e));
    }
  }

  // 🔑 FORGOT PASSWORD bottom sheet
  void showForgotPassword() {
    final sheetFormKey = GlobalKey<FormState>();
    bool sent = false;
    bool sending = false;
    resetEmailController.text = emailController.text.trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) {
        return Padding(
          // move up with the keyboard
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SheetHandle(),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: sent
                          ? _buildResetSent(sheetContext)
                          : Form(
                              key: sheetFormKey,
                              child: Column(
                                key: const ValueKey('form'),
                                children: [
                                  _circleIcon(Icons.lock_reset_rounded),
                                  const SizedBox(height: 16),
                                  Text(
                                    t.forgotPassword,
                                    style: GoogleFonts.playfairDisplay(
                                      color: AppColors.cream,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    t.forgotPasswordInfo,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      color: AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  GoldTextField(
                                    controller: resetEmailController,
                                    hint: 'your@email.com',
                                    icon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: validateEmail,
                                  ),
                                  const SizedBox(height: 22),
                                  GoldButton(
                                    label: t.sendResetLink,
                                    loading: sending,
                                    onPressed: () async {
                                      if (!sheetFormKey.currentState!
                                          .validate()) {
                                        return;
                                      }
                                      FocusScope.of(context).unfocus();
                                      setSheetState(() => sending = true);
                                      try {
                                        // 📧 Firebase sends the reset e-mail
                                        await AuthService.sendPasswordReset(
                                          resetEmailController.text.trim(),
                                        );
                                        // the sheet may be closed by now
                                        if (!context.mounted) return;
                                        setSheetState(() => sent = true);
                                      } catch (e) {
                                        if (sheetContext.mounted) {
                                          showErrorSnack(
                                            sheetContext,
                                            AuthService.messageFor(e),
                                          );
                                        }
                                      }
                                      if (!context.mounted) return;
                                      setSheetState(() => sending = false);
                                    },
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildResetSent(BuildContext sheetContext) {
    return Column(
      key: const ValueKey('sent'),
      children: [
        _circleIcon(Icons.mark_email_read_rounded),
        const SizedBox(height: 16),
        Text(
          t.checkYourInbox,
          style: GoogleFonts.playfairDisplay(
            color: AppColors.cream,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t.resetLinkSent(resetEmailController.text.trim()),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        GoldButton(label: t.done, onPressed: () => Navigator.pop(sheetContext)),
      ],
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.25),
            blurRadius: 18,
          ),
        ],
      ),
      child: Icon(icon, color: AppColors.lightGold, size: 30),
    );
  }

  // ───────────── page ─────────────

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.midnight,
      body: GestureDetector(
        // tap outside the fields => close keyboard
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // 🖼️ photo behind the top of the page (doesn't scroll)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: screenHeight * 0.58,
              child: const AuthBackground(),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      offset: const Offset(0, -20),
                      child: const AuthBrand(),
                    ),
                    const SizedBox(height: 30),
                    FadeSlideIn(delayMs: 250, child: _buildFormCard()),
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delayMs: 420,
                      child: AuthSwitchLink(
                        question: t.noAccount,
                        action: t.createAccount,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpPage(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // 🌐 language (top corner)
            const SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: LanguageButton(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📝 Glass card: email, password, sign in, social
  Widget _buildFormCard() {
    return AuthCard(
      title: t.welcomeBack,
      subtitle: t.signInSubtitle,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(t.emailAddress),
            GoldTextField(
              goldBorder: true,
              controller: emailController,
              hint: 'your@email.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => passwordFocus.requestFocus(),
              validator: validateEmail,
            ),
            const SizedBox(height: 18),
            FieldLabel(t.password),
            GoldTextField(
              goldBorder: true,
              controller: passwordController,
              focusNode: passwordFocus,
              hint: '••••••••',
              icon: Icons.lock_outline_rounded,
              obscureText: !showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => signIn(),
              validator: (v) => validateRequired(v, t.enterPassword),
              suffix: _showPasswordButton(),
            ),
            const SizedBox(height: 10),
            _forgotPasswordLink(),
            const SizedBox(height: 20),
            GoldButton(
              label: t.signIn,
              icon: Icons.arrow_forward_rounded,
              loading: isLoading,
              onPressed: signIn,
            ),
            const SizedBox(height: 24),
            AuthDivider(t.orContinueWith),
            const SizedBox(height: 18),
            AuthGoogleButton(onTap: signInWithGoogle),
          ],
        ),
      ),
    );
  }

  // 👁 show / hide password (icon spins between the two states)
  Widget _showPasswordButton() {
    return IconButton(
      onPressed: () => setState(() => showPassword = !showPassword),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          showPassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          key: ValueKey(showPassword),
          size: 20,
          color: showPassword ? AppColors.lightGold : AppColors.muted,
        ),
      ),
    );
  }

  Widget _forgotPasswordLink() {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: showForgotPassword,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: Text(
          t.forgotPassword,
          style: GoogleFonts.poppins(
            color: AppColors.lightGold,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
