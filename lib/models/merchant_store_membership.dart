/// Store workspace membership returned by `GET /api/sdk/commerce/stores/mine`.
///
/// The [role] and [status] fields come from the backend. Do not infer merchant
/// access from the generic ApplicationUser JWT role list.
class MerchantStoreMembership {
  const MerchantStoreMembership({
    required this.id,
    required this.name,
    required this.slug,
    required this.currency,
    required this.status,
    required this.role,
    required this.defaultShippingFee,
    this.freeShippingThreshold,
    this.createdAt,
  });

  final String id;
  final String name;
  final String slug;
  final String currency;
  final String status;
  final String role;
  final num defaultShippingFee;
  final num? freeShippingThreshold;
  final DateTime? createdAt;

  bool get isOwner => role.toLowerCase() == 'owner';
  bool get isActive => status.toLowerCase() == 'active';
  bool get isPendingApproval => status.toLowerCase() == 'pendingapproval';

  factory MerchantStoreMembership.fromJson(Map<String, dynamic> json) {
    Object? read(String camel, String pascal) => json[camel] ?? json[pascal];
    String stringValue(String camel, String pascal) =>
        read(camel, pascal)?.toString().trim() ?? '';
    num numberValue(String camel, String pascal) {
      final value = read(camel, pascal);
      if (value is num) return value;
      return num.tryParse(value?.toString() ?? '') ?? 0;
    }

    final threshold = read('freeShippingThreshold', 'FreeShippingThreshold');
    final createdAt = read('createdAt', 'CreatedAt');
    return MerchantStoreMembership(
      id: stringValue('id', 'Id'),
      name: stringValue('name', 'Name'),
      slug: stringValue('slug', 'Slug'),
      currency: stringValue('currency', 'Currency'),
      status: stringValue('status', 'Status'),
      role: stringValue('role', 'Role'),
      defaultShippingFee: numberValue(
        'defaultShippingFee',
        'DefaultShippingFee',
      ),
      freeShippingThreshold: threshold is num
          ? threshold
          : num.tryParse(threshold?.toString() ?? ''),
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
    );
  }
}
