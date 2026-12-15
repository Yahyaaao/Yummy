import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/data/user_profile.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/pages/home/widgets/menu_dialogs.dart';
import 'package:gourmet_elite/pages/order/orders_page.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/theme/theme_controller.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/animations.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';
import 'package:gourmet_elite/widgets/language_picker.dart';
import 'package:gourmet_elite/widgets/user_avatar.dart';

/// 👤 Profile: user header, a simple settings list and log out.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.onShowFavorites});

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
    void showFavorites() {
      Navigator.pop(context);
      onShowFavorites();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        FadeSlideIn(child: GoldPageHeader(title: t.myProfile)),
        const SizedBox(height: 34),
        FadeSlideIn(delayMs: 60, child: _buildHeader(context, profile)),
        const SizedBox(height: 34),

        // SETTINGS LIST
        FadeSlideIn(
          delayMs: 180,
          child: Column(
            children: [
              _ProfileRow(
                icon: Icons.receipt_long_outlined,
                label: t.myOrders,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersPage()),
                ),
              ),
              _ProfileRow(
                icon: Icons.badge_outlined,
                label: t.personalInfo,
                value: _contactSummary(profile),
                onTap: () => _showEditSheet(context, profile),
              ),
              _ProfileRow(
                icon: Icons.favorite_border_rounded,
                label: t.myFavorites,
                value: favCount > 0 ? '$favCount' : null,
                onTap: showFavorites,
              ),
              _ProfileRow(
                icon: Icons.notifications_none_rounded,
                label: t.notifications,
                trailing: _GoldSwitch(
                  value: profile.notifications,
                  onChanged: (on) =>
                      UserProfile.update(profile.copyWith(notifications: on)),
                ),
              ),
              _ProfileRow(
                icon: Icons.language_rounded,
                label: t.language,
                value:
                    '${LanguageController.flagOf(LanguageController.locale.value)}  ${t.languageName}',
                onTap: () => showLanguageSheet(context),
              ),
              _ProfileRow(
                icon: Icons.dark_mode_outlined,
                label: t.darkMode,
                showDivider: false,
                trailing: _GoldSwitch(
                  value: ThemeController.isDark.value,
                  onChanged: (_) => ThemeController.toggle(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),

        // LOG OUT
        FadeSlideIn(
          delayMs: 240,
          child: TextButton.icon(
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
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Colors.redAccent.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // "06 12 34 56 78 · Casablanca", or "Not set"
  String _contactSummary(Profile profile) {
    final parts = [
      // \u2066…\u2069 keeps the digits left-to-right inside Arabic text
      if (profile.phone.trim().isNotEmpty) '\u2066${profile.phone}\u2069',
      if (profile.address.trim().isNotEmpty) profile.address,
    ];
    return parts.isEmpty ? t.notSet : parts.join(' · ');
  }

  // Photo (tap to change) + name + e-mail + edit button
  Widget _buildHeader(BuildContext context, Profile profile) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showPhotoSheet(context),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              UserAvatar(profile: profile, size: 76),
              // small camera badge = "you can change it"
              PositionedDirectional(
                end: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold,
                    border: Border.all(color: AppColors.midnight, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    size: 14,
                    color: AppColors.onGold,
                  ),
                ),
              ),
            ],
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
            ],
          ),
        ),
        IconButton(
          tooltip: t.editProfile,
          onPressed: () => _showEditSheet(context, profile),
          icon: Icon(Icons.edit_outlined, color: AppColors.lightGold),
        ),
      ],
    );
  }

  // 📷 Gallery / camera / remove
  void _showPhotoSheet(BuildContext context) {
    final bool hasPhoto = UserProfile.current.value.photo.isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) {
        void choose(ImageSource source) {
          Navigator.pop(sheetContext);
          _pickPhoto(context, source);
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                const SizedBox(height: 18),
                Text(
                  t.profilePhoto,
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _ProfileRow(
                  icon: Icons.photo_library_outlined,
                  label: t.chooseFromGallery,
                  onTap: () => choose(ImageSource.gallery),
                ),
                _ProfileRow(
                  icon: Icons.photo_camera_outlined,
                  label: t.takePhoto,
                  showDivider: hasPhoto,
                  onTap: () => choose(ImageSource.camera),
                ),
                if (hasPhoto)
                  _ProfileRow(
                    icon: Icons.delete_outline_rounded,
                    label: t.removePhoto,
                    showDivider: false,
                    trailing: const SizedBox(),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      UserProfile.update(
                        UserProfile.current.value.copyWith(photo: ''),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Small JPEG (max 400 px) so it fits easily in the user's Firestore
  // document and is saved with the rest of the profile.
  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
        preferredCameraDevice: CameraDevice.front,
      );
      if (file == null) return; // closed without choosing
      final String photo = base64Encode(await file.readAsBytes());
      UserProfile.update(UserProfile.current.value.copyWith(photo: photo));
    } catch (_) {
      if (context.mounted) showErrorSnack(context, t.photoFailed);
    }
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

/// One line of the list: icon, label, optional value, then an arrow
/// (or a [trailing] widget such as a switch).
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.trailing,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 4),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: AppColors.border))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.lightGold, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColors.cream,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Expanded(
              child: value == null
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 12,
                        end: 4,
                      ),
                      child: Text(
                        value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: GoogleFonts.poppins(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded, // flips in Arabic
                  color: AppColors.muted,
                  size: 22,
                ),
          ],
        ),
      ),
    );
  }
}

class _GoldSwitch extends StatelessWidget {
  const _GoldSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.onGold,
        activeTrackColor: AppColors.gold,
        inactiveThumbColor: AppColors.muted,
        inactiveTrackColor: AppColors.fieldFill,
        trackOutlineColor: WidgetStatePropertyAll(
          AppColors.gold.withValues(alpha: 0.5),
        ),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
