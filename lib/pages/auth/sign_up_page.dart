import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/services/auth_service.dart';
import 'package:gourmet_elite/pages/auth/widgets/auth_widgets.dart';
import 'package:gourmet_elite/pages/home/home_page.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';
import 'package:gourmet_elite/widgets/language_picker.dart';

///  Create-account page (same look as the sign-in page).
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmFocus = FocusNode();
  final formKey = GlobalKey<FormState>();

  bool showPassword = false;
  bool acceptedTerms = false;
  bool showTermsError = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmFocus.dispose();
    super.dispose();
  }

  //  CREATE ACCOUNT with Firebase, then go to Home without a way back
  Future<void> createAccount() async {
    FocusScope.of(context).unfocus();
    final bool formOk = formKey.currentState!.validate();
    setState(() => showTermsError = !acceptedTerms);
    if (!formOk || !acceptedTerms) return;

    setState(() => isLoading = true);
    try {
      await AuthService.signUp(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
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

  // go to Home, removing the sign-in / sign-up pages behind it
  void openHome() {
    Navigator.pushAndRemoveUntil(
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
      (route) => false,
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
              height: screenHeight * 0.5,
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
                      child: const AuthBrand(logoSize: 150),
                    ),
                    const SizedBox(height: 26),
                    FadeSlideIn(delayMs: 250, child: _buildFormCard()),
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delayMs: 420,
                      child: AuthSwitchLink(
                        question: t.alreadyHaveAccount,
                        action: t.signIn,
                        // we came from the sign-in page: just go back
                        onTap: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // ← back button
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: _backButton(),
              ),
            ),

            //  language (top corner, opposite the back button)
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

  Widget _backButton() {
    return PressableScale(
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: CircleBorder(
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.pop(context),
          child: const SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: AppColors.buttonLight,
            ),
          ),
        ),
      ),
    );
  }

  //  Glass card: name, email, passwords, terms, button, social
  Widget _buildFormCard() {
    return AuthCard(
      title: t.createAccountTitle,
      subtitle: t.signUpSubtitle,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(t.fullName),
            GoldTextField(
              goldBorder: true,
              controller: nameController,
              hint: 'Sara Benali',
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => emailFocus.requestFocus(),
              validator: (v) => validateRequired(v, t.enterName),
            ),
            const SizedBox(height: 18),
            FieldLabel(t.emailAddress),
            GoldTextField(
              goldBorder: true,
              controller: emailController,
              focusNode: emailFocus,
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
              hint: t.passwordHint,
              icon: Icons.lock_outline_rounded,
              obscureText: !showPassword,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => confirmFocus.requestFocus(),
              validator: (v) {
                if (v == null || v.isEmpty) return t.enterNewPassword;
                if (v.length < 6) return t.atLeast6;
                return null;
              },
              suffix: _showPasswordButton(),
            ),
            const SizedBox(height: 18),
            FieldLabel(t.confirmPassword),
            GoldTextField(
              goldBorder: true,
              controller: confirmController,
              focusNode: confirmFocus,
              hint: '••••••••',
              icon: Icons.lock_reset_rounded,
              obscureText: !showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => createAccount(),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return t.confirmYourPassword;
                }
                if (v != passwordController.text) {
                  return t.passwordsDontMatch;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _termsCheckbox(),
            const SizedBox(height: 20),
            GoldButton(
              label: t.createAccount,
              icon: Icons.arrow_forward_rounded,
              loading: isLoading,
              onPressed: createAccount,
            ),
            const SizedBox(height: 24),
            AuthDivider(t.orSignUpWith),
            const SizedBox(height: 18),
            AuthGoogleButton(onTap: signInWithGoogle),
          ],
        ),
      ),
    );
  }

  // 👁 show / hide both passwords (icon spins between the two states)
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

  //  "I agree to the Terms & Privacy Policy" (required)
  Widget _termsCheckbox() {
    final Color errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() {
            acceptedTerms = !acceptedTerms;
            if (acceptedTerms) showTermsError = false;
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: acceptedTerms,
                    activeColor: AppColors.gold,
                    checkColor: AppColors.onGold,
                    side: BorderSide(
                      color: showTermsError
                          ? errorColor
                          : AppColors.gold.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: (val) => setState(() {
                      acceptedTerms = val ?? false;
                      if (acceptedTerms) showTermsError = false;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: t.iAgreeTo,
                      style: GoogleFonts.poppins(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                      children: [
                        TextSpan(
                          text: t.termsPrivacy,
                          style: GoogleFonts.poppins(
                            color: AppColors.lightGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // small red message when the box wasn't checked
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: showTermsError
              ? Padding(
                  padding: const EdgeInsets.only(left: 30, top: 2),
                  child: Text(
                    t.acceptTerms,
                    style: GoogleFonts.poppins(color: errorColor, fontSize: 11),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
