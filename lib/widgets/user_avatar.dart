import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gourmet_elite/data/user_profile.dart';
import 'package:gourmet_elite/theme/app_colors.dart';

/// 🖼️ Round profile picture with a gold ring: the photo the user chose,
/// or the default picture if there is none.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.profile, this.size = 72});

  final Profile profile;
  final double size;

  static const String defaultImage = 'assets/images/default_avatar.png';

  // decode the base64 photo only once, not on every redraw
  static String? _lastPhoto;
  static Uint8List? _lastBytes;

  static Uint8List? _bytesOf(String photo) {
    if (photo.isEmpty) return null;
    if (photo != _lastPhoto) {
      _lastPhoto = photo;
      try {
        _lastBytes = base64Decode(photo);
      } catch (_) {
        _lastBytes = null; // damaged data => default picture
      }
    }
    return _lastBytes;
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = _bytesOf(profile.photo);

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: ClipOval(
        child: bytes != null
            ? Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true, // no flash when the photo changes
                errorBuilder: (_, _, _) => _default(),
              )
            : _default(),
      ),
    );
  }

  Widget _default() => Image.asset(defaultImage, fit: BoxFit.cover);
}
