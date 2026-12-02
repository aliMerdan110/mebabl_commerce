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
    this.hasVariants = false,
    this.variantCount = 0,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    Object? read(Iterable<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null) return value;
      }
      return null;
    }

    final rawImages = read(const [
      'imageStorageFileIds',
      'ImageStorageFileIds',
      'imageIds',
      'ImageIds',
      'images',
      'Images',
    ]);
    final imageIds = <String>[];
    if (rawImages is List) {
      for (final value in rawImages) {
        String? id;
        if (value is Map) {
          id = (value['storageFileId'] ??
                  value['StorageFileId'] ??
                  value['fileId'] ??
                  value['FileId'] ??
                  value['id'] ??
                  value['Id'])
              ?.toString();
        } else {
          id = value?.toString();
        }
        final normalized = id?.trim();
        if (normalized != null &&
            normalized.isNotEmpty &&
            normalized.toLowerCase() != 'null' &&
            !imageIds.contains(normalized)) {
          imageIds.add(normalized);
        }
      }
    }

    // Merchant and storefront DTOs intentionally expose different image
    // projections. Accept the merchant-style primary ID as a compatibility
    // fallback so a valid linked image is not silently lost by the UI.
    final primaryImageId = read(const [
      'primaryStorageFileId',
      'PrimaryStorageFileId',
      'primaryImageStorageFileId',
      'PrimaryImageStorageFileId',
    ])?.toString().trim();
    if (imageIds.isEmpty &&
        primaryImageId != null &&
        primaryImageId.isNotEmpty &&
        primaryImageId.toLowerCase() != 'null') {
      imageIds.add(primaryImageId);
    }

    return Product(
      id: _string(read(const ['id', 'Id', 'productId', 'ProductId'])),
      name: _string(read(const ['name', 'Name', 'productName', 'ProductName']), fallback: 'Product'),
      description: _nullableString(read(const ['description', 'Description'])),
      storeId: _nullableString(read(const ['storeId', 'StoreId', 'merchantStoreId', 'MerchantStoreId'])),
      storeName: _nullableString(read(const ['storeName', 'StoreName'])),
      storeSlug: _nullableString(read(const ['storeSlug', 'StoreSlug'])),
      categoryId: _nullableString(read(const ['categoryId', 'CategoryId'])),
      sku: _nullableString(read(const ['sku', 'Sku', 'SKU'])),
      slug: _nullableString(read(const ['slug', 'Slug'])),
      price: _number(read(const ['price', 'Price', 'unitPrice', 'UnitPrice'])),
      compareAtPrice: _nullableNumber(read(const ['compareAtPrice', 'CompareAtPrice'])),
      priceRangeMax: _nullableNumber(read(const ['priceRangeMax', 'PriceRangeMax'])),
      currency: _string(read(const ['currency', 'Currency'])),
      stockQuantity: _number(read(const ['stockQuantity', 'StockQuantity'])).toInt(),
      trackInventory: read(const ['trackInventory', 'TrackInventory']) as bool? ?? true,
      weightGrams: _nullableNumber(read(const ['weightGrams', 'WeightGrams']))?.toInt(),
      imageStorageFileIds: List.unmodifiable(imageIds),
      hasVariants: read(const ['hasVariants', 'HasVariants']) as bool? ?? false,
      variantCount: _number(read(const ['variantCount', 'VariantCount'])).toInt(),
      isActive: read(const ['isActive', 'IsActive']) as bool? ?? true,
      createdAt: _date(read(const ['createdAt', 'CreatedAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: _date(read(const ['updatedAt', 'UpdatedAt'])),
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
