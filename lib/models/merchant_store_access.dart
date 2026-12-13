/// Effective permissions for the signed-in account in one merchant store.
/// Values are computed by the backend using the same rules that authorize API calls.
class MerchantStoreAccess {
  const MerchantStoreAccess({
    required this.storeId,
    required this.storeStatus,
    required this.membershipStatus,
    required this.role,
    required this.isOwner,
    required this.permissions,
  });

  final String storeId;
  final String storeStatus;
  final String membershipStatus;
  final String role;
  final bool isOwner;
  final Map<String, bool> permissions;

  bool get isStoreActive => storeStatus.toLowerCase() == 'active';
  bool get isMembershipActive =>
      isOwner || membershipStatus.toLowerCase() == 'active';
  bool can(String permissionCode) => permissions[permissionCode.trim()] == true;

  factory MerchantStoreAccess.fromJson(Map<String, dynamic> json) {
    Object? read(String key) =>
        json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];
    final rawPermissions = read('permissions');
    final permissions = <String, bool>{};
    if (rawPermissions is Map) {
      for (final entry in rawPermissions.entries) {
        if (entry.value is bool)
          permissions[entry.key.toString()] = entry.value as bool;
      }
    }
    return MerchantStoreAccess(
      storeId: read('storeId')?.toString() ?? '',
      storeStatus: read('storeStatus')?.toString() ?? '',
      membershipStatus: read('membershipStatus')?.toString() ?? '',
      role: read('role')?.toString() ?? '',
      isOwner: read('isOwner') == true,
      permissions: Map.unmodifiable(permissions),
    );
  }
}
