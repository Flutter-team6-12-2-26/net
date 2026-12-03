import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for project `khmer-news-c2ab5`.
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
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAxtSCRxyecEIAwODZqgjQ7kCjaPAYV9B4',
    appId: '1:34734427390:web:71dbeb7a33e2dd3d2429af',
    messagingSenderId: '34734427390',
    projectId: 'khmer-news-c2ab5',
    authDomain: 'khmer-news-c2ab5.firebaseapp.com',
    storageBucket: 'khmer-news-c2ab5.firebasestorage.app',
    measurementId: 'G-ET7Y4QRW62',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAxtSCRxyecEIAwODZqgjQ7kCjaPAYV9B4',
    appId: '1:34734427390:web:71dbeb7a33e2dd3d2429af',
    messagingSenderId: '34734427390',
    projectId: 'khmer-news-c2ab5',
    storageBucket: 'khmer-news-c2ab5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAxtSCRxyecEIAwODZqgjQ7kCjaPAYV9B4',
    appId: '1:34734427390:web:71dbeb7a33e2dd3d2429af',
    messagingSenderId: '34734427390',
    projectId: 'khmer-news-c2ab5',
    storageBucket: 'khmer-news-c2ab5.firebasestorage.app',
    iosBundleId: 'com.example.khmerNews',
  );
}
