import 'commerce_advanced_models.dart';

/// Media V1 details returned by GET /api/sdk/media/{mediaId}.
///
/// Product uploads are asynchronous. Consumers should attach a product image
/// only after this model reports `status == 'Ready'`.
class CommerceMediaAsset {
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
  final List<CommerceMediaVariant> variants;

  const CommerceMediaAsset({
    required this.id,
    required this.kind,
    required this.visibility,
    required this.status,
    required this.originalFileName,
    required this.originalContentType,
    required this.originalSizeBytes,
    this.sha256Hash,
    this.width,
    this.height,
    this.durationMilliseconds,
    this.failureCode,
    this.failureMessage,
    this.createdAt,
    required this.originalContentUrl,
    required this.variants,
  });

  bool get isReady => status.toLowerCase() == 'ready';
  bool get hasFailed =>
      const {'failed', 'rejected'}.contains(status.toLowerCase());

  factory CommerceMediaAsset.fromJson(CommerceJson json) => CommerceMediaAsset(
        id: _mediaString(json, 'id'),
        kind: _mediaEnum(json, 'kind', const {1: 'Image', 2: 'Video'}),
        visibility: _mediaEnum(json, 'visibility', const {1: 'Private', 2: 'Public', 3: 'Unlisted'}),
        status: _mediaEnum(json, 'status', const {
          1: 'PendingUpload', 2: 'Uploaded', 3: 'Queued', 4: 'Processing',
          5: 'Ready', 6: 'Failed', 7: 'Rejected', 8: 'DeletionPending',
        }),
        originalFileName: _mediaString(json, 'originalFileName'),
        originalContentType: _mediaString(json, 'originalContentType'),
        originalSizeBytes: _mediaNumber(json, 'originalSizeBytes').toInt(),
        sha256Hash: _mediaNullableString(json, 'sha256Hash'),
        width: _mediaNullableInt(json, 'width'),
        height: _mediaNullableInt(json, 'height'),
        durationMilliseconds: _mediaNullableInt(json, 'durationMilliseconds'),
        failureCode: _mediaNullableString(json, 'failureCode'),
        failureMessage: _mediaNullableString(json, 'failureMessage'),
        createdAt: DateTime.tryParse(_mediaString(json, 'createdAt')),
        originalContentUrl: _mediaString(json, 'originalContentUrl'),
        variants: commerceJsonList(json['variants'] ?? const [], label: 'Media variants')
            .map(CommerceMediaVariant.fromJson)
            .toList(growable: false),
      );
}

class CommerceMediaVariant {
  final String kind;
  final String contentType;
  final String extension;
  final int sizeBytes;
  final int? width;
  final int? height;
  final int? bitrateKbps;
  final String contentUrl;

  const CommerceMediaVariant({
    required this.kind,
    required this.contentType,
    required this.extension,
    required this.sizeBytes,
    this.width,
    this.height,
    this.bitrateKbps,
    required this.contentUrl,
  });

  factory CommerceMediaVariant.fromJson(CommerceJson json) => CommerceMediaVariant(
        kind: _mediaEnum(json, 'kind', const {
          1: 'Thumbnail', 2: 'Preview', 10: 'ImageSmall', 11: 'ImageMedium',
          12: 'ImageLarge', 20: 'Video360p', 21: 'Video480p', 22: 'Video720p',
          23: 'Video1080p', 30: 'HlsMasterPlaylist',
        }),
        contentType: _mediaString(json, 'contentType'),
        extension: _mediaString(json, 'extension'),
        sizeBytes: _mediaNumber(json, 'sizeBytes').toInt(),
        width: _mediaNullableInt(json, 'width'),
        height: _mediaNullableInt(json, 'height'),
        bitrateKbps: _mediaNullableInt(json, 'bitrateKbps'),
        contentUrl: _mediaString(json, 'contentUrl'),
      );
}

Object? _mediaRead(CommerceJson json, String key) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];

String _mediaString(CommerceJson json, String key) =>
    _mediaRead(json, key)?.toString() ?? '';

String _mediaEnum(CommerceJson json, String key, Map<int, String> numericValues) {
  final value = _mediaRead(json, key);
  if (value is num) return numericValues[value.toInt()] ?? value.toInt().toString();
  final text = value?.toString() ?? '';
  final numeric = int.tryParse(text);
  return numeric == null ? text : numericValues[numeric] ?? text;
}

String? _mediaNullableString(CommerceJson json, String key) {
  final value = _mediaRead(json, key)?.toString().trim();
  return value == null || value.isEmpty ? null : value;
}

num _mediaNumber(CommerceJson json, String key) {
  final value = _mediaRead(json, key);
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

int? _mediaNullableInt(CommerceJson json, String key) {
  final value = _mediaRead(json, key);
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
