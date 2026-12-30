import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for KU SHOP Merchant (project: coral-precinct-mvc14, database: ku-shop-db).
class DefaultFirebaseOptions {
  static const String firestoreDatabaseId = 'ku-shop-db';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyABbBTElwJW-RkUxa9P1azzNcu7Bf8twMk',
    appId: '1:647301512669:web:274ffcab7e68250d300a34',
    messagingSenderId: '647301512669',
    projectId: 'coral-precinct-mvc14',
    authDomain: 'coral-precinct-mvc14.firebaseapp.com',
    storageBucket: 'coral-precinct-mvc14.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBz0Urg7MxjQ3n2MfHnBW4F-lZ190EQoL8',
    appId: '1:647301512669:android:a9491a74be81d41a300a34',
    messagingSenderId: '647301512669',
    projectId: 'coral-precinct-mvc14',
    storageBucket: 'coral-precinct-mvc14.firebasestorage.app',
  );
}
