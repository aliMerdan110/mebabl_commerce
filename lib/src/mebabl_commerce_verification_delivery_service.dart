import 'package:mebabl_core/mebabl_core.dart';
import 'package:mebabl_commerce/models/commerce_advanced_models.dart';
import 'package:mebabl_commerce/models/commerce_verification_delivery_models.dart';
import 'package:mebabl_commerce/src/commerce_api_routes.dart';
import 'package:mebabl_commerce/src/mebabl_commerce_service.dart';

/// Merchant verification and independent delivery-driver operations.
/// All commands use the authenticated Application User JWT; approval and
/// shipment assignment are always enforced by the backend.
extension MebablCommerceVerificationDeliveryService on MebablCommerceService {
  Future<String> submitMerchantVerification({
    required String businessType,
    required String businessName,
    required String countryCode,
    required String city,
    required String addressLine,
    required String contactName,
    required String contactEmail,
    required String contactPhone,
    required List<MerchantVerificationDocumentInput> documents,
    String? legalName,
    String? registrationNumber,
    String? taxNumber,
    String? websiteUrl,
    String? description,
  }) async {
    final type = businessType.trim();
    if (!const {'Individual', 'Company'}.contains(type)) {
      throw ArgumentError.value(businessType, 'businessType');
    }
    for (final value in [
      businessName,
      city,
      addressLine,
      contactName,
      contactEmail,
      contactPhone,
      countryCode,
    ]) {
      if (value.trim().isEmpty)
        throw ArgumentError('Required verification fields cannot be empty.');
    }
    if (countryCode.trim().length != 2 ||
        documents.isEmpty ||
        documents.length > 8 ||
        documents.map((x) => x.documentType).toSet().length !=
            documents.length ||
        !documents.any((x) => x.documentType == 'Identity') ||
        (type == 'Company' &&
            !documents.any((x) => x.documentType == 'BusinessRegistration'))) {
      throw ArgumentError(
        'Verification documents or country code do not meet requirements.',
      );
    }
    final response = await core.http.post(
      CommerceApiRoutes.merchantVerificationApply,
      data: {
        'businessType': type,
        'businessName': businessName.trim(),
        'legalName': _optional(legalName),
        'countryCode': countryCode.trim().toUpperCase(),
        'city': city.trim(),
        'addressLine': addressLine.trim(),
        'contactName': contactName.trim(),
        'contactEmail': contactEmail.trim(),
        'contactPhone': contactPhone.trim(),
        'registrationNumber': _optional(registrationNumber),
        'taxNumber': _optional(taxNumber),
        'websiteUrl': _optional(websiteUrl),
        'description': _optional(description),
        'documents': documents.map((x) => x.toJson()).toList(growable: false),
      },
      authMode: MebablAuthMode.user,
    );
    return _createdId(response.data, 'merchant verification');
  }

  Future<MerchantVerificationProfile?> getMyMerchantVerification() async {
    final response = await core.http.get(
      CommerceApiRoutes.merchantVerificationMine,
      authMode: MebablAuthMode.user,
    );
    if (response.data == null) return null;
    return MerchantVerificationProfile.fromJson(
      commerceJsonMap(response.data, label: 'Merchant verification'),
    );
  }

  Future<String> applyAsDeliveryDriver({
    required String fullName,
    required String phone,
    required String vehicleType,
    required List<DeliveryDriverDocumentInput> documents,
    String? vehiclePlateNumber,
    String? licenseNumber,
    DateTime? licenseExpiresAtUtc,
  }) async {
    if (fullName.trim().isEmpty ||
        phone.trim().isEmpty ||
        !const {
          'Motorcycle',
          'Car',
          'Bicycle',
          'Walking',
        }.contains(vehicleType.trim()) ||
        documents.isEmpty ||
        documents.length > 6 ||
        !documents.any((x) => x.documentType == 'Identity')) {
      throw ArgumentError('Driver profile or documents are incomplete.');
    }
    final requiresLicense =
        vehicleType.trim() == 'Car' || vehicleType.trim() == 'Motorcycle';
    if (requiresLicense &&
        (licenseNumber == null ||
            licenseNumber.trim().isEmpty ||
            licenseExpiresAtUtc == null ||
            licenseExpiresAtUtc.toUtc().isBefore(DateTime.now().toUtc()) ||
            !documents.any((x) => x.documentType == 'DriverLicense') ||
            !documents.any((x) => x.documentType == 'VehicleRegistration'))) {
      throw ArgumentError(
        'Cars and motorcycles require a valid license and vehicle-registration document.',
      );
    }
    final response = await core.http.post(
      CommerceApiRoutes.deliveryDriverApply,
      data: {
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'vehicleType': vehicleType.trim(),
        'vehiclePlateNumber': _optional(vehiclePlateNumber),
        'licenseNumber': _optional(licenseNumber),
        'licenseExpiresAtUtc': licenseExpiresAtUtc?.toUtc().toIso8601String(),
        'documents': documents.map((x) => x.toJson()).toList(growable: false),
      },
      authMode: MebablAuthMode.user,
    );
    return _createdId(response.data, 'delivery driver');
  }

  Future<DeliveryDriverProfile?> getMyDeliveryDriver() async {
    final response = await core.http.get(
      CommerceApiRoutes.deliveryDriverMine,
      authMode: MebablAuthMode.user,
    );
    if (response.data == null) return null;
    return DeliveryDriverProfile.fromJson(
      commerceJsonMap(response.data, label: 'Delivery driver profile'),
    );
  }

  Future<void> setDeliveryDriverAvailability(String status) async {
    final normalized = status.trim();
    if (!const {'Available', 'Offline'}.contains(normalized)) {
      throw ArgumentError.value(
        status,
        'status',
        'Expected Available or Offline.',
      );
    }
    await core.http.put(
      CommerceApiRoutes.deliveryDriverAvailability,
      data: {'availabilityStatus': normalized},
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<AvailableDeliveryDriver>> getAvailableDeliveryDrivers(
    String storeId,
  ) async {
    _requireId(storeId, 'storeId');
    final response = await core.http.get(
      CommerceApiRoutes.storeAvailableDrivers(storeId),
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Available delivery drivers')
        .map(AvailableDeliveryDriver.fromJson)
        .where((x) => x.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<DeliveryAssignment>> getStoreDeliveryAssignments(
    String storeId, {
    int page = 1,
    int pageSize = 30,
  }) async {
    _requireId(storeId, 'storeId');
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and 100.',
      );
    }
    final response = await core.http.get(
      CommerceApiRoutes.storeDeliveryAssignments(storeId),
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Store delivery assignments',
    ).map(DeliveryAssignment.fromJson).toList(growable: false);
  }

  Future<String> assignDeliveryDriver({
    required String shipmentId,
    required String deliveryDriverId,
    String? notes,
  }) async {
    _requireId(shipmentId, 'shipmentId');
    _requireId(deliveryDriverId, 'deliveryDriverId');
    final response = await core.http.post(
      CommerceApiRoutes.shipmentDriverAssignment(shipmentId),
      data: {'deliveryDriverId': deliveryDriverId, 'notes': _optional(notes)},
      authMode: MebablAuthMode.user,
    );
    return _createdId(response.data, 'delivery assignment');
  }

  Future<void> cancelDeliveryDriverAssignment({
    required String shipmentId,
    required String assignmentId,
    String? reason,
  }) async {
    _requireId(shipmentId, 'shipmentId');
    _requireId(assignmentId, 'assignmentId');
    if ((reason?.length ?? 0) > 500) {
      throw ArgumentError.value(
        reason,
        'reason',
        'Must not exceed 500 characters.',
      );
    }
    await core.http.post(
      CommerceApiRoutes.cancelShipmentDriverAssignment(
        shipmentId,
        assignmentId,
      ),
      data: {'reason': _optional(reason)},
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<DeliveryAssignment>> getMyDeliveryAssignments({
    int page = 1,
    int pageSize = 30,
  }) async {
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and 100.',
      );
    }
    final response = await core.http.get(
      CommerceApiRoutes.myDeliveryAssignments,
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Driver delivery assignments',
    ).map(DeliveryAssignment.fromJson).toList(growable: false);
  }

  Future<void> respondToDeliveryAssignment({
    required String assignmentId,
    required String decision,
  }) async {
    _requireId(assignmentId, 'assignmentId');
    final normalized = decision.trim();
    if (!const {'Accept', 'Reject'}.contains(normalized)) {
      throw ArgumentError.value(
        decision,
        'decision',
        'Expected Accept or Reject.',
      );
    }
    await core.http.post(
      CommerceApiRoutes.respondToDeliveryAssignment(assignmentId),
      data: {'decision': normalized},
      authMode: MebablAuthMode.user,
    );
  }
}

Object? _optional(String? value) {
  final normalized = value?.trim();
  return normalized == null || normalized.isEmpty ? null : normalized;
}

String _createdId(Object? response, String label) {
  final map = commerceJsonMap(response, label: '$label creation');
  final value = map['id'] ?? map['Id'];
  final id = value?.toString().trim();
  if (id == null || id.isEmpty) {
    throw FormatException('The $label response did not include an ID.');
  }
  return id;
}

void _requireId(String value, String name) {
  if (value.trim().isEmpty) throw ArgumentError.value(value, name);
}
