import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_firebase_client.dart';

class KuOrderRepository {
  FirebaseFirestore get _db => KuFirebaseClient.firestore;

  Future<List<OrderModel>> fetchCustomerOrders(
    String customerId, {
    int limit = 30,
  }) async {
    final snap = await _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .limit(limit)
        .get();
    final list =
        snap.docs.map((d) => OrderModel.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<List<OrderModel>> fetchMerchantOrders(
    String merchantId, {
    int limit = 40,
  }) async {
    final snap = await _db
        .collection('orders')
        .where('merchantId', isEqualTo: merchantId)
        .limit(limit)
        .get();
    final list =
        snap.docs.map((d) => OrderModel.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> transitionOrderStatus({
    required OrderModel order,
    required OrderStatus nextStatus,
    String? reason,
  }) async {
    if (!order.status.canTransitionTo(nextStatus)) {
      throw const KuFailure(
        code: 'invalid-order-transition',
        messageAr: 'لا يمكن تغيير حالة الطلب إلى هذه المرحلة.',
        messageEn: 'Invalid order state transition.',
      );
    }
    await _db.collection('orders').doc(order.id).update({
      'status': nextStatus.value,
      if (reason != null) 'rejectionOrCancelReason': reason,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
