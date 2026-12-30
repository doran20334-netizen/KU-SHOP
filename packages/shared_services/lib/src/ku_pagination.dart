/// Generic cursor-based pagination state for efficient Firestore infinite scrolling.
class KuPageState<T> {
  final List<T> items;
  final bool isLoading;
  final bool hasMore;
  final Object? lastCursor;

  const KuPageState({
    this.items = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.lastCursor,
  });

  KuPageState<T> appendPage({
    required List<T> nextItems,
    required int pageSize,
    Object? nextCursor,
  }) {
    return KuPageState<T>(
      items: [...items, ...nextItems],
      isLoading: false,
      hasMore: nextItems.length >= pageSize,
      lastCursor: nextCursor,
    );
  }
}
