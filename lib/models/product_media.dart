/// Media V1-backed product image metadata returned by the Commerce API.
class ProductImage {
  const ProductImage({
    required this.id,
    required this.productId,
    required this.mediaAssetId,
    required this.sortOrder,
    this.productVariantId,
    this.altText,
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
  /// Relative API URL for the generated thumbnail rendition.
  final String? thumbnailUrl;
  /// Relative API URL for the generated ImageMedium rendition.
  final String? contentUrl;
  /// Relative API URL for the generated ImageLarge rendition.
  final String? largeUrl;

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
        id: _mediaString(json, 'id'),
        productId: _mediaString(json, 'productId'),
        mediaAssetId: _mediaString(json, 'mediaAssetId'),
        productVariantId: _mediaOptionalString(json, 'productVariantId'),
        altText: _mediaOptionalString(json, 'altText'),
        sortOrder: _mediaInt(json, 'sortOrder'),
        width: _mediaNullableInt(json, 'width'),
        height: _mediaNullableInt(json, 'height'),
        thumbnailUrl: _mediaOptionalString(json, 'thumbnailUrl'),
        contentUrl: _mediaOptionalString(json, 'contentUrl'),
        largeUrl: _mediaOptionalString(json, 'largeUrl'),
      );
}

/// Result returned by the product-specific Media V1 upload endpoint (HTTP 202).
class ProductImageUploadResult {
  const ProductImageUploadResult({
    required this.mediaAssetId,
    required this.status,
    required this.visibility,
    required this.maximumSizeBytes,
    required this.mediaDetailsUrl,
    this.nextStep,
  });

  final String mediaAssetId;
  final String status;
  final String visibility;
  final int maximumSizeBytes;
  final String mediaDetailsUrl;
  final String? nextStep;

  bool get isReady => status.toLowerCase() == 'ready';

  factory ProductImageUploadResult.fromJson(Map<String, dynamic> json) =>
      ProductImageUploadResult(
        mediaAssetId: _mediaString(json, 'mediaAssetId'),
        status: _mediaString(json, 'status'),
        visibility: _mediaString(json, 'visibility'),
        maximumSizeBytes: _mediaInt(json, 'maximumSizeBytes'),
        mediaDetailsUrl: _mediaString(json, 'mediaDetailsUrl'),
        nextStep: _mediaOptionalString(json, 'nextStep'),
      );
}

/// Media asset processing state. Use [status] and [variants] to wait until
/// server-generated image renditions are ready before attaching an image.
class MediaAssetDetails {
  const MediaAssetDetails({
    required this.id,
    required this.kind,
    required this.visibility,
    required this.status,
    required this.originalFileName,
    required this.originalContentType,
    required this.originalSizeBytes,
    required this.createdAt,
    required this.originalContentUrl,
    this.sha256Hash,
    this.width,
    this.height,
    this.durationMilliseconds,
    this.failureCode,
    this.failureMessage,
    required this.variants,
  });

  final String id;
  final String kind;
  final String visibility;
  final String status;
  final String originalFileName;
  final String originalContentType;
  final int originalSizeBytes;
  final String? sha256Hash;
  final int? width;
  final int? height;
  final int? durationMilliseconds;
  final String? failureCode;
  final String? failureMessage;
  final DateTime? createdAt;
  final String originalContentUrl;
  final List<MediaAssetVariant> variants;

  bool get isReady => status.toLowerCase() == 'ready';
  bool get hasFailed => status.toLowerCase() == 'failed';

  factory MediaAssetDetails.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'] ?? json['Variants'];
    return MediaAssetDetails(
      id: _mediaString(json, 'id'),
      kind: _mediaString(json, 'kind'),
      visibility: _mediaString(json, 'visibility'),
      status: _mediaString(json, 'status'),
      originalFileName: _mediaString(json, 'originalFileName'),
      originalContentType: _mediaString(json, 'originalContentType'),
      originalSizeBytes: _mediaInt(json, 'originalSizeBytes'),
      sha256Hash: _mediaOptionalString(json, 'sha256Hash'),
      width: _mediaNullableInt(json, 'width'),
      height: _mediaNullableInt(json, 'height'),
      durationMilliseconds: _mediaNullableInt(json, 'durationMilliseconds'),
      failureCode: _mediaOptionalString(json, 'failureCode'),
      failureMessage: _mediaOptionalString(json, 'failureMessage'),
      createdAt: _mediaDate(json, 'createdAt'),
      originalContentUrl: _mediaString(json, 'originalContentUrl'),
      variants: rawVariants is List
          ? rawVariants
              .whereType<Map>()
              .map((item) => MediaAssetVariant.fromJson(
                    item.map((key, value) => MapEntry(key.toString(), value)),
                  ))
              .toList(growable: false)
          : const [],
    );
  }
}

class MediaAssetVariant {
  const MediaAssetVariant({
    required this.kind,
    required this.contentType,
    required this.extension,
    required this.sizeBytes,
    required this.contentUrl,
    this.width,
    this.height,
    this.bitrateKbps,
  });

  final String kind;
  final String contentType;
  final String extension;
  final int sizeBytes;
  final int? width;
  final int? height;
  final int? bitrateKbps;
  final String contentUrl;

  factory MediaAssetVariant.fromJson(Map<String, dynamic> json) =>
      MediaAssetVariant(
        kind: _mediaString(json, 'kind'),
        contentType: _mediaString(json, 'contentType'),
        extension: _mediaString(json, 'extension'),
        sizeBytes: _mediaInt(json, 'sizeBytes'),
        width: _mediaNullableInt(json, 'width'),
        height: _mediaNullableInt(json, 'height'),
        bitrateKbps: _mediaNullableInt(json, 'bitrateKbps'),
        contentUrl: _mediaString(json, 'contentUrl'),
      );
}

String _mediaString(Map<String, dynamic> json, String key) =>
    (json[key] ?? json[_mediaPascal(key)])?.toString() ?? '';

String? _mediaOptionalString(Map<String, dynamic> json, String key) {
  final value = json[key] ?? json[_mediaPascal(key)];
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _mediaInt(Map<String, dynamic> json, String key) {
  final value = json[key] ?? json[_mediaPascal(key)];
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _mediaNullableInt(Map<String, dynamic> json, String key) {
  final value = json[key] ?? json[_mediaPascal(key)];
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

DateTime? _mediaDate(Map<String, dynamic> json, String key) {
  final value = json[key] ?? json[_mediaPascal(key)];
  return value == null ? null : DateTime.tryParse(value.toString());
}

String _mediaPascal(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
