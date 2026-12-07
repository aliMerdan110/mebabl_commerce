import 'commerce_advanced_models.dart';

class Product {
  final String id;
  final String name;
  final String? description;
  final String? storeId;
  final String? storeName;
  final String? storeSlug;
  final String? categoryId;
  final String? sku;
  final String? slug;
  final num price;
  final num? compareAtPrice;
  final num? priceRangeMax;
  final String currency;
  final int stockQuantity;
  final bool trackInventory;
  final int? weightGrams;
  final List<String> imageStorageFileIds;
  final List<CommerceProductImage> images;
  List<String> get imageMediaAssetIds {
    final linkedAssets = images
        .map((image) => image.mediaAssetId)
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    return linkedAssets.isNotEmpty ? linkedAssets : imageStorageFileIds;
  }
  final bool hasVariants;
  final int variantCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Product({
    required this.id,
    required this.name,
    this.description,
    this.storeId,
    this.storeName,
    this.storeSlug,
    this.categoryId,
    this.sku,
    this.slug,
    required this.price,
    this.compareAtPrice,
    this.priceRangeMax,
    this.currency = '',
    this.stockQuantity = 0,
    this.trackInventory = true,
    this.weightGrams,
    this.imageStorageFileIds = const [],
    this.images = const [],
    this.hasVariants = false,
    this.variantCount = 0,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['imageStorageFileIds'] ??
        json['imageIds'] ??
        json['images'];
    final parsedImages = rawImages is List
        ? rawImages.whereType<Map>().map((value) => CommerceProductImage.fromJson(
            value.map((key, item) => MapEntry(key.toString(), item)),
          )).toList(growable: false)
        : const <CommerceProductImage>[];
    final imageIds = rawImages is List
        ? rawImages.map((value) {
            if (value is Map) {
              return (value['mediaAssetId'] ?? value['MediaAssetId'] ??
                  value['storageFileId'] ?? '').toString();
            }
            return value.toString();
          }).where((value) => value.isNotEmpty).toList(growable: false)
        : const <String>[];

    return Product(
      id: _string(json['id'] ?? json['productId']),
      name: _string(json['name'] ?? json['productName'], fallback: 'Product'),
      description: _nullableString(json['description']),
      storeId: _nullableString(json['storeId'] ?? json['merchantStoreId']),
      storeName: _nullableString(json['storeName']),
      storeSlug: _nullableString(json['storeSlug']),
      categoryId: _nullableString(json['categoryId']),
      sku: _nullableString(json['sku']),
      slug: _nullableString(json['slug']),
      price: _number(json['price'] ?? json['unitPrice']),
      compareAtPrice: _nullableNumber(json['compareAtPrice']),
      priceRangeMax: _nullableNumber(json['priceRangeMax']),
      currency: _string(json['currency']),
      stockQuantity: _number(json['stockQuantity']).toInt(),
      trackInventory: json['trackInventory'] as bool? ?? true,
      weightGrams: _nullableNumber(json['weightGrams'])?.toInt(),
      imageStorageFileIds: imageIds,
      images: parsedImages,
      hasVariants: json['hasVariants'] as bool? ?? false,
      variantCount: _number(json['variantCount']).toInt(),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: _date(json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: _date(json['updatedAt']),
    );
  }

  static String _string(Object? value, {String fallback = ''}) {
    final result = value?.toString().trim();
    return result == null || result.isEmpty ? fallback : result;
  }

  static String? _nullableString(Object? value) {
    final result = value?.toString().trim();
    return result == null || result.isEmpty ? null : result;
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;

  static num? _nullableNumber(Object? value) => value == null
      ? null
      : value is num
          ? value
          : num.tryParse(value.toString());

  static DateTime? _date(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
