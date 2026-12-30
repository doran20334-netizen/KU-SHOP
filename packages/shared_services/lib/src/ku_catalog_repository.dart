import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_firebase_client.dart';

class KuCatalogRepository {
  FirebaseFirestore get _db => KuFirebaseClient.firestore;

  Future<List<ProductModel>> fetchPublishedProducts({
    String? categoryId,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    Query<Map<String, dynamic>> query = _db
        .collection('products')
        .where('status', isEqualTo: ProductStatus.published.value)
        .limit(limit);

    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snap = await query.get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.id, d.data()))
        .toList();
  }

  Future<List<CategoryModel>> fetchCategories() async {
    final snap = await _db
        .collection('categories')
        .orderBy('sortOrder')
        .limit(50)
        .get();
    return snap.docs
        .map((d) => CategoryModel.fromMap(d.id, d.data()))
        .toList();
  }

  Future<List<StoreModel>> fetchActiveStores({int limit = 20}) async {
    final snap = await _db
        .collection('stores')
        .where('isActive', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => StoreModel.fromMap(d.id, d.data())).toList();
  }
}
