/// Delivery address owned by the signed-in Application User.
///
/// Records are scoped to the current application and user by the backend.
class CustomerAddress {
  const CustomerAddress({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.line1,
    required this.city,
    required this.country,
    this.line2,
    this.region,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String fullName;
  final String phone;
  final String line1;
  final String? line2;
  final String city;
  final String? region;
  final String? postalCode;
  final String country;
  final num? latitude;
  final num? longitude;
  final bool isDefault;

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    Object? read(String camel, String pascal) => json[camel] ?? json[pascal];
    String text(String camel, String pascal) =>
        read(camel, pascal)?.toString() ?? '';
    num? number(String camel, String pascal) {
      final value = read(camel, pascal);
      if (value is num) return value;
      return num.tryParse(value?.toString() ?? '');
    }

    return CustomerAddress(
      id: text('id', 'Id'),
      fullName: text('fullName', 'FullName'),
      phone: text('phone', 'Phone'),
      line1: text('line1', 'Line1'),
      line2: read('line2', 'Line2')?.toString(),
      city: text('city', 'City'),
      region: read('region', 'Region')?.toString(),
      postalCode: read('postalCode', 'PostalCode')?.toString(),
      country: text('country', 'Country'),
      latitude: number('latitude', 'Latitude'),
      longitude: number('longitude', 'Longitude'),
      isDefault: read('isDefault', 'IsDefault') == true,
    );
  }
}
