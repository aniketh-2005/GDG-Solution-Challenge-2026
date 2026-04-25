// Generated Firebase options for rclos-2c004
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBD17duR4kIespLHwSFvHg0WeJFYDf3G9I',
    authDomain: 'rclos-2c004.firebaseapp.com',
    projectId: 'rclos-2c004',
    storageBucket: 'rclos-2c004.firebasestorage.app',
    messagingSenderId: '211858528040',
    appId: '1:211858528040:web:1df7e0729e7e5b4a6e621d',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAUyHyavSL1R2RC8VBhng2N4V1AY8dSJv4',
    appId: '1:211858528040:android:9c288241d27ac11b6e621d',
    messagingSenderId: '211858528040',
    projectId: 'rclos-2c004',
    storageBucket: 'rclos-2c004.firebasestorage.app',
  );

  // iOS placeholder – add iOS app in Firebase console when needed
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBD17duR4kIespLHwSFvHg0WeJFYDf3G9I',
    appId: '1:211858528040:ios:placeholder',
    messagingSenderId: '211858528040',
    projectId: 'rclos-2c004',
    storageBucket: 'rclos-2c004.firebasestorage.app',
  );
}
