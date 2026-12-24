/// Paginated list returned by the API: `{ items, page, pageSize, total, totalPages }`.
class PageResult<T> {
  const PageResult({required this.items, required this.page, required this.pageSize, required this.total, required this.totalPages});

  factory PageResult.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) item) => PageResult(
    items: (json['items'] as List).cast<Map<String, dynamic>>().map(item).toList(),
    page: (json['page'] as num).toInt(),
    pageSize: (json['pageSize'] as num).toInt(),
    total: (json['total'] as num).toInt(),
    totalPages: (json['totalPages'] as num).toInt(),
  );

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
