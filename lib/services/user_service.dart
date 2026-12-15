import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/data/user_profile.dart';

/// 👤 Keeps the user's profile and favorites in Firestore:
///   users/{uid}  =>  name, email, phone, address, notifications, favorites
///
/// After [start], every change to [UserProfile] or [Favorites]
/// is saved automatically.
class UserService {
  UserService._();

  static bool _listening = false;
  static bool _loading = false; // don't save while we fill in loaded data

  // What we last loaded or saved. Only the differences are sent, so if the
  // data could not be loaded, empty values never replace the saved ones.
  static Profile _lastProfile = const Profile();
  static Set<String> _lastFavorites = {};

  static DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore
      .instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid);

  /// First save, right after creating the account.
  static Future<void> createProfile({
    required String name,
    required String email,
  }) {
    return _doc.set({
      'name': name,
      'email': email,
      'phone': '',
      'address': '',
      'notifications': true,
      'favorites': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Loads the profile + favorites, then starts saving changes.
  static Future<void> start() async {
    final user = FirebaseAuth.instance.currentUser!;
    Map<String, dynamic> data = {};
    try {
      final snap = await _doc.get().timeout(const Duration(seconds: 8));
      data = snap.data() ?? {};
    } catch (_) {
      // offline or slow: keep going with what we know
    }

    _loading = true;
    UserProfile.signIn(user.email ?? ''); // name guessed from the e-mail
    final current = UserProfile.current.value;
    UserProfile.update(
      current.copyWith(
        name: _text(data['name']) ?? _text(user.displayName) ?? current.name,
        phone: _text(data['phone']),
        address: _text(data['address']),
        notifications: data['notifications'] as bool?,
        photo: _text(data['photo']),
      ),
    );
    Favorites.names.value = Set<String>.from(data['favorites'] ?? const []);
    _lastProfile = UserProfile.current.value;
    _lastFavorites = {...Favorites.names.value};
    _loading = false;

    if (!_listening) {
      UserProfile.current.addListener(_saveProfile);
      Favorites.names.addListener(_saveFavorites);
      _listening = true;
    }
  }

  /// On log out: stop saving and forget this user's data.
  static void stop() {
    if (_listening) {
      UserProfile.current.removeListener(_saveProfile);
      Favorites.names.removeListener(_saveFavorites);
      _listening = false;
    }
    UserProfile.update(const Profile());
    Favorites.names.value = {};
  }

  static void _saveProfile() {
    if (_loading || FirebaseAuth.instance.currentUser == null) return;
    final changes = profileChanges(_lastProfile, UserProfile.current.value);
    _lastProfile = UserProfile.current.value;
    if (changes.isEmpty) return;
    _doc.set(changes, SetOptions(merge: true));
  }

  static void _saveFavorites() {
    if (_loading || FirebaseAuth.instance.currentUser == null) return;
    final now = {...Favorites.names.value};
    final added = now.difference(_lastFavorites).toList();
    final removed = _lastFavorites.difference(now).toList();
    _lastFavorites = now;
    // add / remove one by one instead of replacing the whole list
    if (added.isNotEmpty) {
      _doc.set({
        'favorites': FieldValue.arrayUnion(added),
      }, SetOptions(merge: true));
    }
    if (removed.isNotEmpty) {
      _doc.set({
        'favorites': FieldValue.arrayRemove(removed),
      }, SetOptions(merge: true));
    }
  }

  /// Only the fields that are different between [before] and [after].
  @visibleForTesting
  static Map<String, dynamic> profileChanges(Profile before, Profile after) => {
    if (after.name != before.name) 'name': after.name,
    if (after.email != before.email) 'email': after.email,
    if (after.phone != before.phone) 'phone': after.phone,
    if (after.address != before.address) 'address': after.address,
    if (after.notifications != before.notifications)
      'notifications': after.notifications,
    if (after.photo != before.photo) 'photo': after.photo,
  };

  /// null for missing / empty values
  static String? _text(Object? value) =>
      (value is String && value.trim().isNotEmpty) ? value : null;
}
