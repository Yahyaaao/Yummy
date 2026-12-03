import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/pages/home/home_page.dart';
import 'package:my_first/pages/login_pages/login_page.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/widgets/animations.dart';

class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key});

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  // 🎨 COLORS — come from AppColors, so they follow light / dark mode
  static Color get midnight => AppColors.midnight; // page background
  static Color get surface => AppColors.surface; // cards
  static Color get surfaceDark => AppColors.surfaceDark; // card gradient end
  static Color get fieldFill => AppColors.fieldFill; // inputs
  static Color get gold => AppColors.gold;
  static Color get lightGold => AppColors.lightGold;
  static Color get cream => AppColors.cream;
  static Color get muted => AppColors.muted;
  static Color get border => AppColors.border;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final resetEmailController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final formKey = GlobalKey<FormState>();

  bool rememberMe = false;
  bool showPassword = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // rebuild so the focused field can glow
    emailFocus.addListener(() => setState(() {}));
    passwordFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    resetEmailController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre e-mail';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Veuillez saisir un e-mail valide';
    }
    return null;
  }

  // 🔐 SIGN IN (fake loading, then go to Home without a way back)
  Future<void> signIn() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => isLoading = false);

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

  void showComingSoon(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$provider sign-in is coming soon'),
        backgroundColor: surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 🔑 FORGOT PASSWORD bottom sheet
  void showForgotPassword() {
    final sheetFormKey = GlobalKey<FormState>();
    bool sent = false;
    resetEmailController.text = emailController.text.trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceDark,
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
                    // gold handle
                    Container(
                      width: 45,
                      height: 4,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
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
                                    'Forgot Password?',
                                    style: GoogleFonts.playfairDisplay(
                                      color: cream,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Enter your email and we'll send you a link to reset your password.",
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      color: muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  _buildField(
                                    controller: resetEmailController,
                                    hint: 'your@email.com',
                                    icon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: validateEmail,
                                  ),
                                  const SizedBox(height: 22),
                                  _goldButton(
                                    label: 'Send Reset Link',
                                    onPressed: () {
                                      if (sheetFormKey.currentState!
                                          .validate()) {
                                        FocusScope.of(context).unfocus();
                                        setSheetState(() => sent = true);
                                      }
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
          'Check your inbox',
          style: GoogleFonts.playfairDisplay(
            color: cream,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We sent a reset link to\n${resetEmailController.text.trim()}',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: muted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        _goldButton(
          label: 'Done',
          onPressed: () => Navigator.pop(sheetContext),
        ),
      ],
    );
  }

  // ───────────── reusable pieces ─────────────

  Widget _circleIcon(IconData icon) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: surface,
        border: Border.all(color: gold, width: 1.5),
        boxShadow: [
          BoxShadow(color: gold.withValues(alpha: 0.25), blurRadius: 18),
        ],
      ),
      child: Icon(icon, color: lightGold, size: 30),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: cream,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  // Input that glows gold only while focused
  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    FocusNode? focusNode,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
    String? Function(String?)? validator,
  }) {
    final bool focused = focusNode?.hasFocus ?? false;

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: focused ? 0.3 : 0.0),
            blurRadius: focused ? 16 : 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscure,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        validator: validator,
        cursorColor: lightGold,
        style: GoogleFonts.poppins(color: cream, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: muted.withValues(alpha: 0.5),
            fontSize: 14,
          ),
          prefixIcon: Icon(icon, size: 20, color: focused ? lightGold : muted),
          suffixIcon: suffix,
          filled: true,
          fillColor: fieldFill,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: outline(border),
          focusedBorder: outline(lightGold, 1.6),
          errorBorder: outline(Colors.redAccent.withValues(alpha: 0.7)),
          focusedErrorBorder: outline(Colors.redAccent, 1.6),
          errorStyle: GoogleFonts.poppins(
            color: Colors.redAccent,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  // Gold gradient button with optional loading spinner
  Widget _goldButton({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    IconData? icon,
  }) {
    return PressableScale(
      pressedScale: 0.96,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.buttonLight,
              AppColors.buttonMid,
              AppColors.buttonDark,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gold.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: AppColors.onGold,
            disabledForegroundColor: AppColors.onGold,
            shadowColor: Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: loading
                ? const SizedBox(
                    key: ValueKey('loading'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.onGold,
                    ),
                  )
                : Row(
                    key: const ValueKey('label'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(icon, size: 20),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _socialButton({required Widget leading, required String label}) {
    return PressableScale(
      pressedScale: 0.95,
      child: OutlinedButton(
        onPressed: () => showComingSoon(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: cream,
          backgroundColor: fieldFill,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────── page ─────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: midnight,
      body: GestureDetector(
        // tap outside the fields => close keyboard
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHero(),

              // Form card overlaps the photo a little
              Transform.translate(
                offset: const Offset(0, -36),
                child: FadeSlideIn(delayMs: 320, child: _buildFormCard()),
              ),

              // Create account link
              FadeSlideIn(
                delayMs: 480,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account?",
                      style: GoogleFonts.poppins(color: muted, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: Text(
                        'Create Account',
                        style: GoogleFonts.poppins(
                          color: lightGold,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // 🖼️ Photo + brand + welcome text
  Widget _buildHero() {
    return SizedBox(
      height: 330,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/restaurant1.jpg', fit: BoxFit.cover),

          // fades the photo into the page background
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.25),
                  midnight,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // brand (same as Home)
                  FadeSlideIn(
                    offset: const Offset(0, -20),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [surface, surfaceDark],
                            ),
                            border: Border.all(color: gold, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: gold.withValues(alpha: 0.3),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.restaurant_menu_rounded,
                            size: 22,
                            color: lightGold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GOURMET ELITE',
                              style: GoogleFonts.poppins(
                                color: lightGold,
                                fontSize: 15,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'FINE DINING EXPERIENCE',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFB8A98A),
                                fontSize: 8,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FadeSlideIn(
                    delayMs: 100,
                    child: Text(
                      'WELCOME BACK',
                      style: GoogleFonts.poppins(
                        color: lightGold,
                        fontSize: 13,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeSlideIn(
                    delayMs: 180,
                    child: Text(
                      'A Taste of Luxury',
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeSlideIn(
                    delayMs: 260,
                    child: Text(
                      'Sign in to continue your dining experience.',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📝 Email, password, remember me, sign in, social
  Widget _buildFormCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [surface, surfaceDark],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: gold.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Email Address'),
            _buildField(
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
            _label('Password'),
            _buildField(
              controller: passwordController,
              focusNode: passwordFocus,
              hint: '••••••••',
              icon: Icons.lock_outline_rounded,
              obscure: !showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => signIn(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez saisir votre mot de passe';
                }
                return null;
              },
              suffix: IconButton(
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
                    color: showPassword ? lightGold : muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Remember me + Forgot password
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => rememberMe = !rememberMe),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: rememberMe,
                            activeColor: gold,
                            checkColor: AppColors.onGold,
                            side: BorderSide(
                              color: gold.withValues(alpha: 0.7),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onChanged: (val) =>
                                setState(() => rememberMe = val ?? false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Remember me',
                          style: GoogleFonts.poppins(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: showForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    'Forgot Password?',
                    style: GoogleFonts.poppins(
                      color: lightGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            _goldButton(
              label: 'Sign In',
              icon: Icons.arrow_forward_rounded,
              loading: isLoading,
              onPressed: signIn,
            ),
            const SizedBox(height: 22),

            // ── or continue with ──
            Row(
              children: [
                Expanded(child: Divider(color: border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or continue with',
                    style: GoogleFonts.poppins(color: muted, fontSize: 12),
                  ),
                ),
                Expanded(child: Divider(color: border)),
              ],
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: _socialButton(
                    label: 'Google',
                    leading: Text(
                      'G',
                      style: GoogleFonts.poppins(
                        color: lightGold,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _socialButton(
                    label: 'Apple',
                    leading: const Icon(Icons.apple, size: 22),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
