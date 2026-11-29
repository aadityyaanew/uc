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
    apiKey: 'AIzaSyArfEalifZVrt3Rn02K0au_YE9Vw3AC5ks',
    appId: '1:641389628878:web:cc57e39362e5616ecd2f9f',
    messagingSenderId: '641389628878',
    projectId: 'ucapp-68568',
    authDomain: 'ucapp-68568.firebaseapp.com',
    storageBucket: 'ucapp-68568.firebasestorage.app',
    measurementId: 'G-432RN1YBDX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC-6o7TOV6DZpaGNBv0oOoAwGK9oOlq-8Y',
    appId: '1:641389628878:android:37cfb24f58a1dc59cd2f9f',
    messagingSenderId: '641389628878',
    projectId: 'ucapp-68568',
    storageBucket: 'ucapp-68568.firebasestorage.app',
  );
}
