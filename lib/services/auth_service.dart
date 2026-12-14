import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/services/user_service.dart';

/// 🔐 Sign in / sign up / log out with Firebase Authentication.
class AuthService {
  AuthService._();

  /// false in widget tests (Firebase is not started there)
  static bool get ready => Firebase.apps.isNotEmpty;

  /// The signed-in user, or null.
  static User? get currentUser =>
      ready ? FirebaseAuth.instance.currentUser : null;

  static Future<void> signIn(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await UserService.start();
  }

  static Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    await credential.user!.updateDisplayName(name);
    await UserService.createProfile(name: name, email: email);
    await UserService.start();
  }

  static bool _googleStarted = false;

  /// 🇬 Google account picker, then Firebase sign-in with that account.
  /// Returns false if the user closed the picker.
  static Future<bool> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleStarted) {
      // the client id is read from android/app/google-services.json
      await google.initialize();
      _googleStarted = true;
    }

    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }

    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    final result = await FirebaseAuth.instance.signInWithCredential(credential);

    // first time with this Google account => create the profile
    if (result.additionalUserInfo?.isNewUser ?? false) {
      await UserService.createProfile(
        name: result.user?.displayName ?? account.displayName ?? '',
        email: result.user?.email ?? account.email,
      );
    }
    await UserService.start();
    return true;
  }

  /// Firebase sends an e-mail with a link to choose a new password.
  static Future<void> sendPasswordReset(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);

  static Future<void> signOut() async {
    UserService.stop();
    // so next time Google asks which account to use
    if (_googleStarted) await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }

  /// Turns a Firebase error into a short message for the user.
  static String messageFor(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return t.errWrongCredentials;
        case 'email-already-in-use':
          return t.errEmailInUse;
        case 'invalid-email':
          return t.errInvalidEmail;
        case 'weak-password':
          return t.errWeakPassword;
        case 'user-disabled':
          return t.errUserDisabled;
        case 'too-many-requests':
          return t.errTooManyRequests;
        case 'network-request-failed':
          return t.errNoInternet;
        case 'operation-not-allowed':
          return t.errEmailSignInDisabled;
      }
      // Authentication not set up in the Firebase console yet
      if ((error.message ?? '').contains('CONFIGURATION_NOT_FOUND')) {
        return t.errEmailSignInDisabled;
      }
    }
    if (error is GoogleSignInException) {
      return t.errGoogleFailed;
    }
    return t.errGeneric;
  }
}
