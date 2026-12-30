import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_firebase_client.dart';

class KuNotificationService {
  FirebaseFirestore get _db => KuFirebaseClient.firestore;

  Future<List<NotificationModel>> fetchNotifications(
    String userId, {
    int limit = 30,
  }) async {
    if (!KuFirebaseClient.isInitialized) return const [];
    final snap = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => NotificationModel.fromMap(d.id, d.data()))
        .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    if (!KuFirebaseClient.isInitialized) return;
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead(String userId) async {
    if (!KuFirebaseClient.isInitialized) return;
    final snap = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .limit(50)
        .get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// Registers an FCM device token on the user's Firestore document for push delivery.
  Future<void> registerDeviceToken({
    required String userId,
    required String fcmToken,
    required String platform,
  }) async {
    if (!KuFirebaseClient.isInitialized || fcmToken.trim().isEmpty) return;
    await _db.collection('users').doc(userId).set({
      'fcmTokens': FieldValue.arrayUnion([fcmToken.trim()]),
      'lastPlatform': platform,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
