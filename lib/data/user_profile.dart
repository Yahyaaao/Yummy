import 'package:flutter/foundation.dart';

/// 👤 The signed-in user's details.
class Profile {
  const Profile({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.notifications = true,
    this.photo = '',
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final bool notifications; // order & booking updates
  final String photo; // picture chosen by the user (base64 JPEG), or ''

  /// "Sara Benali" => "SB", empty name => "?"
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Profile copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    bool? notifications,
    String? photo,
  }) => Profile(
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    notifications: notifications ?? this.notifications,
    photo: photo ?? this.photo,
  );
}

/// Kept in memory while the app runs. Any widget can listen to [current].
class UserProfile {
  UserProfile._();

  static final ValueNotifier<Profile> current = ValueNotifier(const Profile());

  /// Called after sign-in: the name is guessed from the e-mail
  /// ("sara.benali@mail.com" => "Sara Benali") until the user edits it.
  static void signIn(String email) {
    final String guessed = email
        .split('@')
        .first
        .split(RegExp(r'[._\-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
    current.value = current.value.copyWith(email: email, name: guessed);
  }

  static void update(Profile profile) => current.value = profile;
}
