import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Centralized Firebase entry point connecting all 3 apps to `ku-shop-db`.
class KuFirebaseClient {
  KuFirebaseClient._();

  static bool _initialized = false;
  static const String databaseId = 'ku-shop-db';

  static bool get isInitialized => _initialized;

  static Future<void> initialize({required FirebaseOptions options}) async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp(options: options);
      if (kIsWeb) {
        try {
          await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
        } catch (e) {
          debugPrint('FirebaseAuth setPersistence warning: $e');
        }
      }
      _initialized = true;
    } catch (e) {
      debugPrint('KuFirebaseClient init warning: $e');
      _initialized = false;
    }
  }

  static FirebaseAuth get auth => FirebaseAuth.instance;

  static FirebaseFirestore get firestore => FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: databaseId,
      );
}
