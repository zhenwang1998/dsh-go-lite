/// Sort orders shared across the community directory.
enum MarketSort { defaultOrder, trending, downloads, likes, newest }

/// Sorts [items] stably by [sort], using only local metadata. Engagement
/// counts were removed with the online market client, so download/like/
/// trending orders fall back to [fallbackScoreOf] (when provided) and
/// otherwise keep the catalog order.
List<T> sortByEngagement<T>(
  List<T> items,
  MarketSort sort, {
  DateTime? Function(T item)? dateOf,
  num? Function(T item)? fallbackScoreOf,
}) {
  if (sort == MarketSort.defaultOrder || items.length < 2) {
    return List<T>.of(items);
  }
  final indexed = [
    for (var i = 0; i < items.length; i++)
      (index: i, item: items[i], date: dateOf?.call(items[i]), fallback: fallbackScoreOf?.call(items[i])),
  ];

  int compareFallback(num? a, num? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  indexed.sort((a, b) {
    final cmp = switch (sort) {
      MarketSort.defaultOrder => 0,
      MarketSort.trending || MarketSort.downloads || MarketSort.likes => compareFallback(a.fallback, b.fallback),
      MarketSort.newest => () {
        final da = a.date;
        final db = b.date;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      }(),
    };
    return cmp != 0 ? cmp : a.index.compareTo(b.index);
  });

  return [for (final entry in indexed) entry.item];
}
