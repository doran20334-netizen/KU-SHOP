import 'package:ku_shared_models/ku_shared_models.dart';

/// Dedicated search provider interface designed for Firestore queries today
/// and drop-in Algolia / Meilisearch / Typesense integration in the future.
abstract class KuSearchProvider {
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    int? minPriceIqd,
    int? maxPriceIqd,
    String? brand,
    double? minRating,
    bool onlyInStock = false,
    int limit = 20,
  });
}
