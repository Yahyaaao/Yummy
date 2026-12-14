import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/data/user_profile.dart';
import 'package:gourmet_elite/pages/home/widgets/menu_dialogs.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';

/// 👤 Profile: user card, stats, personal info, preferences, shortcuts.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.cartCount,
    required this.onOpenCart,
    required this.onShowFavorites,
  });

  final int cartCount;
  final VoidCallback onOpenCart;
  final VoidCallback onShowFavorites; // switches Home to the Favorites view

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.midnight,
      body: SafeArea(
        // redraw when the profile or the favorites change
        child: ValueListenableBuilder<Profile>(
          valueListenable: UserProfile.current,
          builder: (context, profile, _) => ValueListenableBuilder<Set<String>>(
            valueListenable: Favorites.names,
            builder: (context, favorites, _) =>
                _buildContent(context, profile, favorites.length),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Profile profile, int favCount) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        FadeSlideIn(
          child: GoldPageHeader(
            title: t.myProfile,
            subtitle: t.profileSubtitle,
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(delayMs: 80, child: _buildUserCard(context, profile)),
        const SizedBox(height: 16),
        FadeSlideIn(delayMs: 160, child: _buildStats(context, favCount)),
        const SizedBox(height: 16),

        // PERSONAL INFO
        FadeSlideIn(
          delayMs: 240,
          child: SectionCard(
            title: t.personalInfo,
            icon: Icons.badge_rounded,
            child: Column(
              children: [
                _InfoRow(Icons.person_outline_rounded, t.name, profile.name),
                _InfoRow(Icons.mail_outline_rounded, t.email, profile.email),
                _InfoRow(Icons.phone_outlined, t.phone, profile.phone),
                _InfoRow(
                  Icons.location_on_outlined,
                  t.address,
                  profile.address,
                ),
                const SizedBox(height: 4),
                GoldButton(
                  label: t.editProfile,
                  icon: Icons.edit_rounded,
                  onPressed: () => _showEditSheet(context, profile),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // LOG OUT
        FadeSlideIn(
          delayMs: 320,
          child: OutlinedButton.icon(
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            label: Text(
              t.logOut,
              style: GoogleFonts.poppins(
                color: Colors.redAccent,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Avatar with initials + name + e-mail + member badge
  Widget _buildUserCard(BuildContext context, Profile profile) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold.withValues(alpha: 0.18),
            AppColors.surfaceDark,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.buttonLight, AppColors.buttonMid],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.4),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Text(
              profile.initials,
              style: GoogleFonts.playfairDisplay(
                color: AppColors.onGold,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name.isEmpty ? t.guest : profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (profile.email.isNotEmpty)
                  Text(
                    profile.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.workspace_premium_rounded,
                        size: 14,
                        color: AppColors.lightGold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        t.goldMember,
                        style: GoogleFonts.poppins(
                          color: AppColors.lightGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Two tappable tiles: favorites count and cart count
  Widget _buildStats(BuildContext context, int favCount) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFFFF4D67),
            value: '$favCount',
            label: t.favorites,
            onTap: () {
              Navigator.pop(context);
              onShowFavorites();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: Icons.shopping_bag_rounded,
            iconColor: AppColors.lightGold,
            value: '$cartCount',
            label: t.inYourCart,
            onTap: onOpenCart,
          ),
        ),
      ],
    );
  }

  void _showEditSheet(BuildContext context, Profile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => _EditProfileSheet(profile: profile),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 26),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        color: AppColors.cream,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// "📞 Phone   06 12 34 56 78" (or "Not set")
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.lightGold, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isEmpty ? t.notSet : value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: value.isEmpty
                    ? AppColors.muted.withValues(alpha: 0.6)
                    : AppColors.cream,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontStyle: value.isEmpty ? FontStyle.italic : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ✏️ Bottom sheet to edit name, e-mail, phone and address
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});
  final Profile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(text: widget.profile.name);
  late final emailController = TextEditingController(
    text: widget.profile.email,
  );
  late final phoneController = TextEditingController(
    text: widget.profile.phone,
  );
  late final addressController = TextEditingController(
    text: widget.profile.address,
  );

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    UserProfile.update(
      widget.profile.copyWith(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.profileUpdated)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // move up above the keyboard
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                const SizedBox(height: 18),
                Text(
                  t.editProfile,
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                FieldLabel(t.fullName),
                GoldTextField(
                  controller: nameController,
                  hint: t.yourName,
                  icon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => validateRequired(v, t.enterName),
                ),
                const SizedBox(height: 14),
                FieldLabel(t.email),
                GoldTextField(
                  controller: emailController,
                  hint: 'you@example.com',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: 14),
                FieldLabel(t.phoneOptional),
                GoldTextField(
                  controller: phoneController,
                  hint: '06 12 34 56 78',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? null : validatePhone(v),
                ),
                const SizedBox(height: 14),
                FieldLabel(t.addressOptional),
                GoldTextField(
                  controller: addressController,
                  hint: t.addressHintShort,
                  icon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => save(),
                ),
                const SizedBox(height: 22),
                GoldButton(
                  label: t.saveChanges,
                  icon: Icons.check_rounded,
                  onPressed: save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
