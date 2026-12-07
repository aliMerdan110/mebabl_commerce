/// Typed storefront extensions and lightweight finance/shipping records.
///
/// The complex administrative aggregates intentionally retain their original
/// JSON payload in `data`, so additive backend DTO fields remain forward-compatible.

typedef CommerceJson = Map<String, dynamic>;

/// Product image reference returned by Commerce catalog and merchant APIs.
/// `mediaAssetId` is the Media V1 identifier; it is not a StoredFile ID.
class CommerceMediaUploadResult {
  const CommerceMediaUploadResult({
    required this.mediaAssetId,
    required this.status,
    required this.visibility,
    this.maximumSizeBytes,
    this.maximumDurationSeconds,
    this.mediaDetailsUrl,
    this.nextStep,
  });

  final String mediaAssetId;
  final String status;
  final String visibility;
  final int? maximumSizeBytes;
  final int? maximumDurationSeconds;
  final String? mediaDetailsUrl;
  final String? nextStep;

  bool get isReady => status.toLowerCase() == 'ready';

  factory CommerceMediaUploadResult.fromJson(CommerceJson json) {
    Object? read(String key) => json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];
    final size = read('maximumSizeBytes');
    final duration = read('maximumDurationSeconds');
    return CommerceMediaUploadResult(
      mediaAssetId: (read('mediaAssetId') ?? read('id'))?.toString() ?? '',
      status: read('status')?.toString() ?? '',
      visibility: read('visibility')?.toString() ?? '',
      maximumSizeBytes: size is num ? size.toInt() : int.tryParse(size?.toString() ?? ''),
      maximumDurationSeconds: duration is num ? duration.toInt() : int.tryParse(duration?.toString() ?? ''),
      mediaDetailsUrl: read('mediaDetailsUrl')?.toString(),
      nextStep: read('nextStep')?.toString(),
    );
  }
}

class CommerceProductImage {
  const CommerceProductImage({
    required this.id,
    required this.productId,
    required this.mediaAssetId,
    this.productVariantId,
    this.altText,
    required this.sortOrder,
    this.width,
    this.height,
    this.thumbnailUrl,
    this.contentUrl,
    this.largeUrl,
  });

  final String id;
  final String productId;
  final String mediaAssetId;
  final String? productVariantId;
  final String? altText;
  final int sortOrder;
  final int? width;
  final int? height;
  final String? thumbnailUrl;
  final String? contentUrl;
  final String? largeUrl;

  factory CommerceProductImage.fromJson(CommerceJson json) {
    final width = _readValue(json, 'width');
    final height = _readValue(json, 'height');
    return CommerceProductImage(
      id: _readString(json, 'id'),
      productId: _readString(json, 'productId'),
      mediaAssetId: _readString(json, 'mediaAssetId', 'MediaAssetId'),
      productVariantId: _readNullableString(json, 'productVariantId'),
      altText: _readNullableString(json, 'altText'),
      sortOrder: _readInt(json, 'sortOrder'),
      width: width == null ? null : _readInt(json, 'width', 'Width'),
      height: height == null ? null : _readInt(json, 'height', 'Height'),
      thumbnailUrl: _readNullableString(json, 'thumbnailUrl'),
      contentUrl: _readNullableString(json, 'contentUrl'),
      largeUrl: _readNullableString(json, 'largeUrl'),
    );
  }
}

CommerceJson commerceJsonMap(Object? value, {String label = 'Commerce response'}) {
  if (value is Map<String, dynamic>) return Map<String, dynamic>.from(value);
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  throw FormatException('$label must be a JSON object.');
}

List<CommerceJson> commerceJsonList(
  Object? value, {
  String label = 'Commerce response',
}) {
  Object? source = value;
  if (source is Map) {
    final map = commerceJsonMap(source, label: label);
    source = map['items'] ?? map['results'] ?? map['data'] ??
        map['events'] ?? map['trackingEvents'] ?? map['records'];
  }
  if (source is! List) {
    throw FormatException('$label must be a JSON array or paged object.');
  }
  return source
      .whereType<Map>()
      .map((item) => item.map((key, itemValue) =>
          MapEntry(key.toString(), itemValue)))
      .toList(growable: false);
}

Object? _readValue(CommerceJson json, String key, [String? fallbackKey]) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'] ??
    (fallbackKey == null ? null : json[fallbackKey]);

String _readString(CommerceJson json, String key, [String? fallbackKey]) =>
    _readValue(json, key, fallbackKey)?.toString() ?? '';

String? _readNullableString(CommerceJson json, String key) {
  final value = _readValue(json, key);
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

num _readNumber(CommerceJson json, String key, [String? fallbackKey]) {
  final value = _readValue(json, key, fallbackKey);
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

num? _readNullableNumber(CommerceJson json, String key) {
  final value = _readValue(json, key);
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString());
}

int _readInt(CommerceJson json, String key, [String? fallbackKey]) =>
    _readNumber(json, key, fallbackKey).toInt();

bool _readBool(CommerceJson json, String key, {bool fallback = false}) =>
    _readValue(json, key) is bool ? _readValue(json, key) as bool : fallback;

DateTime? _readDate(CommerceJson json, String key) {
  final value = _readValue(json, key);
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

class ProductOptionValue {
  final String id;
  final String value;
  final int position;

  const ProductOptionValue({
    required this.id,
    required this.value,
    required this.position,
  });

  factory ProductOptionValue.fromJson(CommerceJson json) => ProductOptionValue(
        id: _readString(json, 'id'),
        value: _readString(json, 'value'),
        position: _readInt(json, 'position'),
      );
}

class ProductOption {
  final String id;
  final String name;
  final int position;
  final bool isRequired;
  final List<ProductOptionValue> values;

  const ProductOption({
    required this.id,
    required this.name,
    required this.position,
    required this.isRequired,
    required this.values,
  });

  factory ProductOption.fromJson(CommerceJson json) {
    final raw = json['values'];
    return ProductOption(
      id: _readString(json, 'id'),
      name: _readString(json, 'name'),
      position: _readInt(json, 'position'),
      isRequired: _readBool(json, 'isRequired'),
      values: raw is List
          ? raw.whereType<Map>().map((item) => ProductOptionValue.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              )).toList(growable: false)
          : const [],
    );
  }
}

class VariantOptionSelection {
  final String optionId;
  final String optionName;
  final String valueId;
  final String value;

  const VariantOptionSelection({
    required this.optionId,
    required this.optionName,
    required this.valueId,
    required this.value,
  });

  factory VariantOptionSelection.fromJson(CommerceJson json) =>
      VariantOptionSelection(
        optionId: _readString(json, 'optionId'),
        optionName: _readString(json, 'optionName'),
        valueId: _readString(json, 'valueId'),
        value: _readString(json, 'value'),
      );
}

class ProductVariant {
  final String id;
  final String sku;
  final String? barcode;
  final String displayName;
  final num price;
  final num? compareAtPrice;
  final int? availableQuantity;
  final bool trackInventory;
  final int? weightGrams;
  final bool isActive;
  final List<VariantOptionSelection> options;
  final List<String> imageStorageFileIds;
  final List<CommerceProductImage> images;
  List<String> get imageMediaAssetIds {
    final linkedAssets = images
        .map((image) => image.mediaAssetId)
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    return linkedAssets.isNotEmpty ? linkedAssets : imageStorageFileIds;
  }

  const ProductVariant({
    required this.id,
    required this.sku,
    this.barcode,
    required this.displayName,
    required this.price,
    this.compareAtPrice,
    this.availableQuantity,
    required this.trackInventory,
    this.weightGrams,
    required this.isActive,
    required this.options,
    required this.imageStorageFileIds,
    this.images = const [],
  });

  factory ProductVariant.fromJson(CommerceJson json) {
    final rawOptions = json['options'];
    final rawImages = json['images'] ?? json['Images'] ??
        json['imageStorageFileIds'] ?? json['ImageStorageFileIds'];
    return ProductVariant(
      id: _readString(json, 'id'),
      sku: _readString(json, 'sku'),
      barcode: _readNullableString(json, 'barcode'),
      displayName: _readString(json, 'displayName'),
      price: _readNumber(json, 'price'),
      compareAtPrice: _readNullableNumber(json, 'compareAtPrice'),
      availableQuantity: json['availableQuantity'] == null
          ? null
          : _readInt(json, 'availableQuantity'),
      trackInventory: _readBool(json, 'trackInventory', fallback: true),
      weightGrams: json['weightGrams'] == null ? null : _readInt(json, 'weightGrams'),
      isActive: _readBool(json, 'isActive', fallback: true),
      options: rawOptions is List
          ? rawOptions.whereType<Map>().map((item) =>
              VariantOptionSelection.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              )).toList(growable: false)
          : const [],
      imageStorageFileIds: rawImages is List
          ? rawImages.map((item) {
              if (item is Map) {
                final map = item.map((key, value) => MapEntry(key.toString(), value));
                return (map['mediaAssetId'] ?? map['MediaAssetId'] ?? '').toString();
              }
              return item.toString();
            }).where((id) => id.isNotEmpty).toList(growable: false)
          : const [],
      images: rawImages is List
          ? rawImages.whereType<Map>().map((item) => CommerceProductImage.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            )).toList(growable: false)
          : const [],
    );
  }
}

class ProductVariantCatalog {
  final String productId;
  final String productName;
  final String currency;
  final List<ProductOption> options;
  final List<ProductVariant> variants;

  const ProductVariantCatalog({
    required this.productId,
    required this.productName,
    required this.currency,
    required this.options,
    required this.variants,
  });

  factory ProductVariantCatalog.fromJson(CommerceJson json) {
    final rawOptions = json['options'];
    final rawVariants = json['variants'];
    return ProductVariantCatalog(
      productId: _readString(json, 'productId'),
      productName: _readString(json, 'productName'),
      currency: _readString(json, 'currency'),
      options: rawOptions is List
          ? rawOptions.whereType<Map>().map((item) => ProductOption.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              )).toList(growable: false)
          : const [],
      variants: rawVariants is List
          ? rawVariants.whereType<Map>().map((item) => ProductVariant.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              )).toList(growable: false)
          : const [],
    );
  }
}

class StorefrontPromotion {
  final String id;
  final String storeId;
  final String name;
  final String? description;
  final String triggerType;
  final String? code;
  final String discountType;
  final num discountValue;
  final num minimumOrderAmount;
  final num? maximumDiscountAmount;
  final String currency;
  final DateTime? startsAtUtc;
  final DateTime? endsAtUtc;
  final List<String> productIds;

  const StorefrontPromotion({
    required this.id,
    required this.storeId,
    required this.name,
    this.description,
    required this.triggerType,
    this.code,
    required this.discountType,
    required this.discountValue,
    required this.minimumOrderAmount,
    this.maximumDiscountAmount,
    required this.currency,
    this.startsAtUtc,
    this.endsAtUtc,
    required this.productIds,
  });

  factory StorefrontPromotion.fromJson(CommerceJson json) {
    final rawProducts = json['productIds'];
    return StorefrontPromotion(
      id: _readString(json, 'id'),
      storeId: _readString(json, 'storeId'),
      name: _readString(json, 'name'),
      description: _readNullableString(json, 'description'),
      triggerType: _readString(json, 'triggerType'),
      code: _readNullableString(json, 'code'),
      discountType: _readString(json, 'discountType'),
      discountValue: _readNumber(json, 'discountValue'),
      minimumOrderAmount: _readNumber(json, 'minimumOrderAmount'),
      maximumDiscountAmount: _readNullableNumber(json, 'maximumDiscountAmount'),
      currency: _readString(json, 'currency'),
      startsAtUtc: _readDate(json, 'startsAtUtc'),
      endsAtUtc: _readDate(json, 'endsAtUtc'),
      productIds: rawProducts is List
          ? rawProducts.map((item) => item.toString()).toList(growable: false)
          : const [],
    );
  }
}

class StorefrontProductVideo {
  final String mediaAssetId;
  final String? caption;
  final int sortOrder;
  final int durationMilliseconds;
  final int? width;
  final int? height;
  final String contentUrl;
  final String posterUrl;

  const StorefrontProductVideo({
    required this.mediaAssetId,
    this.caption,
    required this.sortOrder,
    required this.durationMilliseconds,
    this.width,
    this.height,
    required this.contentUrl,
    required this.posterUrl,
  });

  factory StorefrontProductVideo.fromJson(CommerceJson json) =>
      StorefrontProductVideo(
        mediaAssetId: _readString(json, 'mediaAssetId'),
        caption: _readNullableString(json, 'caption'),
        sortOrder: _readInt(json, 'sortOrder'),
        durationMilliseconds: _readInt(json, 'durationMilliseconds'),
        width: json['width'] == null ? null : _readInt(json, 'width'),
        height: json['height'] == null ? null : _readInt(json, 'height'),
        contentUrl: _readString(json, 'contentUrl'),
        posterUrl: _readString(json, 'posterUrl'),
      );
}

class CommercePaymentSession {
  final String paymentAttemptId;
  final String orderId;
  final String provider;
  final String status;
  final String? checkoutUrl;
  final DateTime? expiresAtUtc;
  final num amount;
  final String currency;
  final String? failureCode;
  final String? failureReason;

  const CommercePaymentSession({
    required this.paymentAttemptId,
    required this.orderId,
    required this.provider,
    required this.status,
    this.checkoutUrl,
    this.expiresAtUtc,
    required this.amount,
    required this.currency,
    this.failureCode,
    this.failureReason,
  });

  factory CommercePaymentSession.fromJson(CommerceJson json) =>
      CommercePaymentSession(
        paymentAttemptId: _readString(json, 'paymentAttemptId'),
        orderId: _readString(json, 'orderId'),
        provider: _readString(json, 'provider'),
        status: _readString(json, 'status'),
        checkoutUrl: _readNullableString(json, 'checkoutUrl'),
        expiresAtUtc: _readDate(json, 'expiresAtUtc'),
        amount: _readNumber(json, 'amount'),
        currency: _readString(json, 'currency'),
        failureCode: _readNullableString(json, 'failureCode'),
        failureReason: _readNullableString(json, 'failureReason'),
      );
}

class CommerceInvoice {
  final String id;
  final String invoiceNumber;
  final String invoiceType;
  final String status;
  final String currency;
  final num subtotal;
  final num shippingAmount;
  final num discountAmount;
  final num taxAmount;
  final num totalAmount;
  final DateTime? issuedAtUtc;
  final List<CommerceJson> lines;
  final CommerceJson data;

  const CommerceInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.invoiceType,
    required this.status,
    required this.currency,
    required this.subtotal,
    required this.shippingAmount,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.issuedAtUtc,
    required this.lines,
    required this.data,
  });

  factory CommerceInvoice.fromJson(CommerceJson json) => CommerceInvoice(
        id: _readString(json, 'id'),
        invoiceNumber: _readString(json, 'invoiceNumber'),
        invoiceType: _readString(json, 'invoiceType'),
        status: _readString(json, 'status', 'invoiceStatus'),
        currency: _readString(json, 'currency'),
        subtotal: _readNumber(json, 'subtotal'),
        shippingAmount: _readNumber(json, 'shippingAmount'),
        discountAmount: _readNumber(json, 'discountAmount'),
        taxAmount: _readNumber(json, 'taxAmount'),
        totalAmount: _readNumber(json, 'totalAmount'),
        issuedAtUtc: _readDate(json, 'issuedAtUtc'),
        lines: commerceJsonList(json['lines'], label: 'Invoice lines'),
        data: Map<String, dynamic>.unmodifiable(json),
      );
}

class CommerceAnalyticsDashboard {
  final DateTime? fromUtc;
  final DateTime? toUtc;
  final int ordersCount;
  final int cancelledOrdersCount;
  final num averageOrderValue;
  final num grossSales;
  final num discounts;
  final num taxes;
  final num shipping;
  final num refunds;
  final num netSales;
  final num cancellationRate;
  final num refundRate;
  final List<CommerceJson> daily;
  final List<CommerceJson> topProducts;
  final List<CommerceJson> stores;
  final List<CommerceJson> coupons;

  const CommerceAnalyticsDashboard({
    this.fromUtc,
    this.toUtc,
    required this.ordersCount,
    required this.cancelledOrdersCount,
    required this.averageOrderValue,
    required this.grossSales,
    required this.discounts,
    required this.taxes,
    required this.shipping,
    required this.refunds,
    required this.netSales,
    required this.cancellationRate,
    required this.refundRate,
    required this.daily,
    required this.topProducts,
    required this.stores,
    required this.coupons,
  });

  factory CommerceAnalyticsDashboard.fromJson(CommerceJson json) =>
      CommerceAnalyticsDashboard(
        fromUtc: _readDate(json, 'fromUtc'),
        toUtc: _readDate(json, 'toUtc'),
        ordersCount: _readInt(json, 'ordersCount'),
        cancelledOrdersCount: _readInt(json, 'cancelledOrdersCount'),
        averageOrderValue: _readNumber(json, 'averageOrderValue'),
        grossSales: _readNumber(json, 'grossSales'),
        discounts: _readNumber(json, 'discounts'),
        taxes: _readNumber(json, 'taxes'),
        shipping: _readNumber(json, 'shipping'),
        refunds: _readNumber(json, 'refunds'),
        netSales: _readNumber(json, 'netSales'),
        cancellationRate: _readNumber(json, 'cancellationRate'),
        refundRate: _readNumber(json, 'refundRate'),
        daily: commerceJsonList(json['daily'], label: 'Analytics daily'),
        topProducts: commerceJsonList(json['topProducts'], label: 'Top products'),
        stores: commerceJsonList(json['stores'], label: 'Store performance'),
        coupons: commerceJsonList(json['coupons'], label: 'Coupon performance'),
      );
}
