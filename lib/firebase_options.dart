import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for project: ucapp-68568
/// Generated/configured for Flutter Web and Android.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBhEEFfgJwk9oiJWg71zQkgOf5XQJPmuU',
    appId: '1:71023679186:web:7ffabe538a082d4cf47f0b',
    messagingSenderId: '71023679186',
    projectId: 'ucapp-23326',
    authDomain: 'ucapp-23326.firebaseapp.com',
    storageBucket: 'ucapp-23326.firebasestorage.app',
    measurementId: 'G-59SXCK923B',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBqTaX_zLyKm1glqB7Qz-QZtEeOXkz1zng',
    appId: '1:71023679186:android:c4bac79747324cecf47f0b',
    messagingSenderId: '71023679186',
    projectId: 'ucapp-23326',
    storageBucket: 'ucapp-23326.firebasestorage.app',
  );
}
