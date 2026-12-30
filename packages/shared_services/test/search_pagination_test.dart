import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';

void main() {
  group('KuSearchCache', () {
    test('stores and retrieves cached results within TTL', () {
      final cache = KuSearchCache(ttl: const Duration(minutes: 1));
      const p = ProductModel(
        id: 'p1',
        merchantId: 'm1',
        storeId: 's1',
        storeName: 'Baghdad Tech',
        titleAr: 'سماعة',
        titleEn: 'Headphones',
        description: 'Audio',
        categoryId: 'electronics',
        subCategory: 'audio',
        brand: 'Sony',
        sku: 'SKU1',
        priceIqd: 25000,
        stock: 5,
      );
      cache.put('q1', [p]);
      expect(cache.get('q1')?.length, 1);
      expect(cache.get('missing'), isNull);
    });
  });

  group('KuPageState', () {
    test('tracks cursor pagination and hasMore accurately', () {
      const initial = KuPageState<String>();
      final page1 = initial.appendPage(
        nextItems: ['a', 'b'],
        pageSize: 2,
        nextCursor: 'cursor_2',
      );
      expect(page1.items, ['a', 'b']);
      expect(page1.hasMore, isTrue);

      final page2 = page1.appendPage(
        nextItems: ['c'],
        pageSize: 2,
        nextCursor: 'cursor_3',
      );
      expect(page2.items, ['a', 'b', 'c']);
      expect(page2.hasMore, isFalse);
    });
  });
}
