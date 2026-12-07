import 'product_media.dart';

import 'commerce_advanced_models.dart';

/// Product record returned by the authenticated merchant-catalog endpoints.
class MerchantStoreProduct {
  const MerchantStoreProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.stockQuantity,
    required this.trackInventory,
    required this.isActive,
    this.description,
    this.sku,
    this.slug,
    this.compareAtPrice,
    this.categoryId,
    this.primaryMediaAssetId,
    this.images = const [],
    this.createdAt,
    this.hasVariants = false,
    this.variantCount = 0,
    this.variantStockQuantity = 0,
  });

  final String id;
  final String name;
  final String? description;
  final String? sku;
  final String? slug;
  final num price;
  final num? compareAtPrice;
  final String currency;
  final int stockQuantity;
  final bool trackInventory;
  final bool isActive;
  final String? categoryId;
  final String? primaryMediaAssetId;
  final List<ProductImage> images;
  final DateTime? createdAt;
  final bool hasVariants;
  final int variantCount;
  final int variantStockQuantity;

  ProductImage? get primaryImage {
    if (images.isEmpty) return null;
    final primaryId = primaryMediaAssetId;
    if (primaryId != null) {
      for (final image in images) {
        if (image.mediaAssetId == primaryId) return image;
      }
    }
    final productImages = images.where((image) => image.productVariantId == null).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (productImages.isNotEmpty) return productImages.first;
    final ordered = [...images]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return ordered.first;
  }

  factory MerchantStoreProduct.fromJson(CommerceJson json) {
    Object? read(String key) => json[key] ?? json[_pascal(key)];
    String? optionalString(String key) {
      final value = read(key)?.toString().trim();
      return value == null || value.isEmpty ? null : value;
    }
    num number(String key) {
      final value = read(key);
      if (value is num) return value;
      return num.tryParse(value?.toString() ?? '') ?? 0;
    }

    return MerchantStoreProduct(
      id: read('id')?.toString() ?? '',
      name: read('name')?.toString() ?? '',
      description: optionalString('description'),
      sku: optionalString('sku'),
      slug: optionalString('slug'),
      price: number('price'),
      compareAtPrice: read('compareAtPrice') == null ? null : number('compareAtPrice'),
      currency: read('currency')?.toString() ?? '',
      stockQuantity: number('stockQuantity').toInt(),
      trackInventory: read('trackInventory') is bool ? read('trackInventory') as bool : true,
      isActive: read('isActive') is bool ? read('isActive') as bool : false,
      categoryId: optionalString('categoryId'),
      primaryMediaAssetId: optionalString('primaryMediaAssetId'),
      images: read('images') is List
          ? (read('images') as List).whereType<Map>().map((item) => ProductImage.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              )).toList(growable: false)
          : const [],
      createdAt: DateTime.tryParse(read('createdAt')?.toString() ?? ''),
      hasVariants: read('hasVariants') == true,
      variantCount: number('variantCount').toInt(),
      variantStockQuantity: number('variantStockQuantity').toInt(),
    );
  }
}

/// Authenticated merchant category record.
class MerchantProductCategory {
  const MerchantProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.parentCategoryId,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? parentCategoryId;
  final int sortOrder;
  final bool isActive;

  factory MerchantProductCategory.fromJson(CommerceJson json) {
    Object? read(String key) => json[key] ?? json[_pascal(key)];
    return MerchantProductCategory(
      id: read('id')?.toString() ?? '',
      name: read('name')?.toString() ?? '',
      slug: read('slug')?.toString() ?? '',
      description: read('description')?.toString(),
      parentCategoryId: read('parentCategoryId')?.toString(),
      sortOrder: _intValue(read('sortOrder')),
      isActive: read('isActive') is bool ? read('isActive') as bool : true,
    );
  }
}

/// Inventory ledger movement for a product or one of its variants.
class MerchantInventoryMovement {
  const MerchantInventoryMovement({
    required this.id,
    required this.quantityChange,
    required this.balanceAfter,
    required this.reason,
    required this.createdAt,
    this.referenceType,
    this.referenceId,
    this.notes,
    this.productVariantId,
    this.variantSku,
    this.variantName,
    this.warehouseId,
    this.reservedQuantityChange = 0,
    this.idempotencyKey,
    this.quarantinedQuantityChange = 0,
  });

  final String id;
  final int quantityChange;
  final int balanceAfter;
  final String reason;
  final String? referenceType;
  final String? referenceId;
  final String? notes;
  final DateTime? createdAt;
  final String? productVariantId;
  final String? variantSku;
  final String? variantName;
  final String? warehouseId;
  final int reservedQuantityChange;
  final String? idempotencyKey;
  final int quarantinedQuantityChange;

  factory MerchantInventoryMovement.fromJson(CommerceJson json) {
    Object? read(String key) => json[key] ?? json[_pascal(key)];
    return MerchantInventoryMovement(
      id: read('id')?.toString() ?? '',
      quantityChange: _intValue(read('quantityChange')),
      balanceAfter: _intValue(read('balanceAfter')),
      reason: read('reason')?.toString() ?? '',
      referenceType: read('referenceType')?.toString(),
      referenceId: read('referenceId')?.toString(),
      notes: read('notes')?.toString(),
      createdAt: DateTime.tryParse(read('createdAt')?.toString() ?? ''),
      productVariantId: read('productVariantId')?.toString(),
      variantSku: read('variantSku')?.toString(),
      variantName: read('variantName')?.toString(),
      warehouseId: read('warehouseId')?.toString(),
      reservedQuantityChange: _intValue(read('reservedQuantityChange')) ,
      idempotencyKey: read('idempotencyKey')?.toString(),
      quarantinedQuantityChange: _intValue(read('quarantinedQuantityChange')) ,
    );
  }
}

/// Merchant video link. The asset itself is uploaded/processed by Media V1.
class MerchantProductVideo {
  const MerchantProductVideo({
    required this.id,
    required this.mediaAssetId,
    this.caption,
    required this.sortOrder,
    required this.durationMilliseconds,
    this.width,
    this.height,
    required this.originalSizeBytes,
    this.createdAt,
  });

  final String id;
  final String mediaAssetId;
  final String? caption;
  final int sortOrder;
  final int durationMilliseconds;
  final int? width;
  final int? height;
  final int originalSizeBytes;
  final DateTime? createdAt;

  factory MerchantProductVideo.fromJson(CommerceJson json) {
    Object? read(String key) => json[key] ?? json[_pascal(key)];
    return MerchantProductVideo(
      id: read('id')?.toString() ?? '',
      mediaAssetId: read('mediaAssetId')?.toString() ?? '',
      caption: read('caption')?.toString(),
      sortOrder: _intValue(read('sortOrder')),
      durationMilliseconds: _intValue(read('durationMilliseconds')),
      width: read('width') == null ? null : _intValue(read('width')),
      height: read('height') == null ? null : _intValue(read('height')),
      originalSizeBytes: _intValue(read('originalSizeBytes')),
      createdAt: DateTime.tryParse(read('createdAt')?.toString() ?? ''),
    );
  }
}

/// Input for a product option value such as Black, White, Small or Large.
class MerchantProductOptionValueInput {
  const MerchantProductOptionValueInput(this.value, {this.position = 0});
  final String value;
  final int position;

  CommerceJson toJson() => {'Value': value.trim(), 'Position': position};
}

String _pascal(String value) => value.isEmpty
    ? value
    : '${value[0].toUpperCase()}${value.substring(1)}';

int _intValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
