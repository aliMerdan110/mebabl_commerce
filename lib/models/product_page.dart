import 'commerce_advanced_models.dart';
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

  factory ProductPage.fromJson(
    Map<String, dynamic> json, {
    CommerceUrlResolver? resolveMediaUrl,
  }) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ProductPage(
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? rawItems.length,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? rawItems.length,
      items: rawItems
          .whereType<Map>()
          .map(
            (item) => Product.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
              resolveMediaUrl: resolveMediaUrl,
            ),
          )
          .toList(growable: false),
    );
  }
}
