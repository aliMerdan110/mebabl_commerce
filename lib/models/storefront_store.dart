class StorefrontStore {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String currency;
  final num defaultShippingFee;
  final num? freeShippingThreshold;
  final String? logoStorageFileId;
  final String? bannerStorageFileId;

  const StorefrontStore({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.currency,
    this.defaultShippingFee = 0,
    this.freeShippingThreshold,
    this.logoStorageFileId,
    this.bannerStorageFileId,
  });

  factory StorefrontStore.fromJson(Map<String, dynamic> json) {
    return StorefrontStore(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      currency: json['currency']?.toString() ?? '',
      defaultShippingFee: _number(json['defaultShippingFee']),
      freeShippingThreshold: _nullableNumber(json['freeShippingThreshold']),
      logoStorageFileId: json['logoStorageFileId']?.toString(),
      bannerStorageFileId: json['bannerStorageFileId']?.toString(),
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;

  static num? _nullableNumber(Object? value) => value == null
      ? null
      : value is num
          ? value
          : num.tryParse(value.toString());
}
