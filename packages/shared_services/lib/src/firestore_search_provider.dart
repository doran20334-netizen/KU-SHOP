import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_firebase_client.dart';
import 'search_provider.dart';

class _CachedSearchEntry {
  final List<ProductModel> results;
  final DateTime expiresAt;

  const _CachedSearchEntry({required this.results, required this.expiresAt});
}

/// Bounded TTL cache preventing excessive Firestore reads on repeated queries.
class KuSearchCache {
  final Duration ttl;
  final Map<String, _CachedSearchEntry> _store = {};

  KuSearchCache({this.ttl = const Duration(seconds: 60)});

  List<ProductModel>? get(String key) {
    final entry = _store[key];
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _store.remove(key);
      return null;
    }
    return entry.results;
  }

  void put(String key, List<ProductModel> results) {
    if (_store.length >= 40) {
      _store.remove(_store.keys.first);
    }
    _store[key] = _CachedSearchEntry(
      results: results,
      expiresAt: DateTime.now().add(ttl),
    );
  }

  void clear() => _store.clear();
}

/// Firestore-compatible search implementation with strict read bounds & caching.
class FirestoreSearchProvider implements KuSearchProvider {
  final KuSearchCache _cache;

  FirestoreSearchProvider({KuSearchCache? cache})
      : _cache = cache ?? KuSearchCache();

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    int? minPriceIqd,
    int? maxPriceIqd,
    String? brand,
    double? minRating,
    bool onlyInStock = false,
    int limit = 20,
  }) async {
    final cacheKey =
        '${query.trim().toLowerCase()}|$categoryId|$minPriceIqd|$maxPriceIqd|$brand|$minRating|$onlyInStock|$limit';
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    if (!KuFirebaseClient.isInitialized) return const [];

    Query<Map<String, dynamic>> q = KuFirebaseClient.firestore
        .collection('products')
        .where('status', isEqualTo: ProductStatus.published.value);

    if (categoryId != null && categoryId.isNotEmpty) {
      q = q.where('categoryId', isEqualTo: categoryId);
    }
    if (brand != null && brand.isNotEmpty) {
      q = q.where('brand', isEqualTo: brand);
    }

    // Never download unbounded collections into memory
    final snap = await q.limit(limit.clamp(1, 40)).get();
    final needle = query.trim().toLowerCase();

    final results = snap.docs
        .map((d) => ProductModel.fromMap(d.id, d.data()))
        .where((p) {
      if (minPriceIqd != null && p.priceIqd < minPriceIqd) return false;
      if (maxPriceIqd != null && p.priceIqd > maxPriceIqd) return false;
      if (minRating != null && p.rating < minRating) return false;
      if (onlyInStock && !p.isInStock) return false;
      if (needle.isNotEmpty) {
        return p.titleAr.toLowerCase().contains(needle) ||
            p.titleEn.toLowerCase().contains(needle) ||
            p.brand.toLowerCase().contains(needle) ||
            p.storeName.toLowerCase().contains(needle);
      }
      return true;
    }).toList();

    _cache.put(cacheKey, results);
    return results;
  }
}
