// File generated manually from Firebase CLI app configs for labexam2-vallescas.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBYlEa1TBPiGOcMDz9OAvLFh_jHAlOw9mo',
    appId: '1:993548021332:web:194f8447bb2428059f87c1',
    messagingSenderId: '993548021332',
    projectId: 'labexam2-vallescas',
    authDomain: 'labexam2-vallescas.firebaseapp.com',
    storageBucket: 'labexam2-vallescas.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0QB8x5ZXNbFbhVjYL22NQVnzHFF7TIco',
    appId: '1:993548021332:android:251b89298ecd85fd9f87c1',
    messagingSenderId: '993548021332',
    projectId: 'labexam2-vallescas',
    storageBucket: 'labexam2-vallescas.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBYlEa1TBPiGOcMDz9OAvLFh_jHAlOw9mo',
    appId: '1:993548021332:web:194f8447bb2428059f87c1',
    messagingSenderId: '993548021332',
    projectId: 'labexam2-vallescas',
    authDomain: 'labexam2-vallescas.firebaseapp.com',
    storageBucket: 'labexam2-vallescas.firebasestorage.app',
  );
}
