import 'product.dart';

class ProductPage {
  final int page;
  final int pageSize;
  final int totalCount;
  final List<Product> items;

  const ProductPage({
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.items,
  });

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    final rawValue = json['items'] ?? json['Items'];
    final rawItems = rawValue is List ? rawValue : const <dynamic>[];
    final pageValue = json['page'] ?? json['Page'];
    final pageSizeValue = json['pageSize'] ?? json['PageSize'];
    final totalCountValue = json['totalCount'] ?? json['TotalCount'];
    return ProductPage(
      page: (pageValue as num?)?.toInt() ?? 1,
      pageSize: (pageSizeValue as num?)?.toInt() ?? rawItems.length,
      totalCount: (totalCountValue as num?)?.toInt() ?? rawItems.length,
      items: rawItems
          .whereType<Map>()
          .map((item) => Product.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .toList(growable: false),
    );
  }
}
