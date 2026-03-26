// File: lib/firebase_options.dart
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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for fuchsia.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyC06Kti7U2fUp5K9nd-Do2lmk-7GLdB_50",
    authDomain: "bruna-ferreira-nails.firebaseapp.com",
    databaseURL: "https://bruna-ferreira-nails-default-rtdb.firebaseio.com",
    projectId: "bruna-ferreira-nails",
    storageBucket: "bruna-ferreira-nails.firebasestorage.app",
    messagingSenderId: "645722220321",
    appId: "1:645722220321:web:7ee4493bbf4d1597330060",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyC06Kti7U2fUp5K9nd-Do2lmk-7GLdB_50",
    appId: "1:645722220321:android:7ee4493bbf4d1597330060",
    messagingSenderId: "645722220321",
    projectId: "bruna-ferreira-nails",
    storageBucket: "bruna-ferreira-nails.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyC06Kti7U2fUp5K9nd-Do2lmk-7GLdB_50",
    appId: "1:645722220321:ios:7ee4493bbf4d1597330060",
    messagingSenderId: "645722220321",
    projectId: "bruna-ferreira-nails",
    storageBucket: "bruna-ferreira-nails.firebasestorage.app",
    iosBundleId: "com.example.brunaFerreiraNails",
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: "AIzaSyC06Kti7U2fUp5K9nd-Do2lmk-7GLdB_50",
    appId: "1:645722220321:ios:7ee4493bbf4d1597330060",
    messagingSenderId: "645722220321",
    projectId: "bruna-ferreira-nails",
    storageBucket: "bruna-ferreira-nails.firebasestorage.app",
    iosBundleId: "com.example.brunaFerreiraNails",
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: "AIzaSyC06Kti7U2fUp5K9nd-Do2lmk-7GLdB_50",
    appId: "1:645722220321:windows:7ee4493bbf4d1597330060",
    messagingSenderId: "645722220321",
    projectId: "bruna-ferreira-nails",
    storageBucket: "bruna-ferreira-nails.firebasestorage.app",
  );
}