// Firebase settings for this app (project: gourmet-elite-app).
// Generated from the Firebase console config — regenerate with:
//   flutterfire configure --project=gourmet-elite-app
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        // iOS / desktop use the web settings (works for Auth + Firestore)
        return web;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAwSnWs22I3jbA_fanxobvkMriKZv2_XZc',
    appId: '1:89058263397:android:773ad4d0440643af52218c',
    messagingSenderId: '89058263397',
    projectId: 'gourmet-elite-app',
    storageBucket: 'gourmet-elite-app.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB-ccbZnig_I78rqscPETDKGOwgmh9YtZ8',
    appId: '1:89058263397:web:5c69e5d8151464cd52218c',
    messagingSenderId: '89058263397',
    projectId: 'gourmet-elite-app',
    authDomain: 'gourmet-elite-app.firebaseapp.com',
    storageBucket: 'gourmet-elite-app.firebasestorage.app',
  );
}
