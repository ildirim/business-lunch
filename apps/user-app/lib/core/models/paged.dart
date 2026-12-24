import 'page.dart';

/// Accumulated infinite-scroll state.
class Paged<T> {
  const Paged({required this.items, required this.page, required this.totalPages, required this.total, this.loadingMore = false, this.moreError});

  factory Paged.first(PageResult<T> result) => Paged(items: result.items, page: result.page, totalPages: result.totalPages, total: result.total);

  final List<T> items;
  final int page;
  final int totalPages;
  final int total;
  final bool loadingMore;
  final Object? moreError;

  bool get hasMore => page < totalPages;

  Paged<T> append(PageResult<T> next) => Paged(items: [...items, ...next.items], page: next.page, totalPages: next.totalPages, total: next.total);

  Paged<T> copyWith({bool? loadingMore, Object? moreError, bool clearError = false}) => Paged(
    items: items,
    page: page,
    totalPages: totalPages,
    total: total,
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: clearError ? null : moreError ?? this.moreError,
  );
}
