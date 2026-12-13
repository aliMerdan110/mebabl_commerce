import 'commerce_advanced_models.dart';

Object? _value(CommerceJson json, String camel, [String? pascal]) =>
    json[camel] ??
    json[pascal ?? '${camel[0].toUpperCase()}${camel.substring(1)}'];

String _text(CommerceJson json, String camel, [String? pascal]) =>
    (_value(json, camel, pascal)?.toString() ?? '').trim();

DateTime? _date(CommerceJson json, String camel, [String? pascal]) {
  final raw = _value(json, camel, pascal)?.toString();
  return raw == null || raw.isEmpty ? null : DateTime.tryParse(raw)?.toUtc();
}

int? _int(CommerceJson json, String camel, [String? pascal]) {
  final raw = _value(json, camel, pascal);
  return raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
}

class MerchantVerificationDocumentInput {
  const MerchantVerificationDocumentInput({
    required this.mediaAssetId,
    required this.documentType,
    this.documentNumber,
    this.expiresAtUtc,
  });

  final String mediaAssetId;
  final String documentType;
  final String? documentNumber;
  final DateTime? expiresAtUtc;

  CommerceJson toJson() => {
    'mediaAssetId': mediaAssetId,
    'documentType': documentType,
    if (documentNumber != null && documentNumber!.trim().isNotEmpty)
      'documentNumber': documentNumber!.trim(),
    if (expiresAtUtc != null)
      'expiresAtUtc': expiresAtUtc!.toUtc().toIso8601String(),
  };
}

class MerchantVerificationDocument {
  const MerchantVerificationDocument({
    required this.id,
    required this.documentType,
    this.mediaAssetId,
    required this.status,
    this.reviewNote,
    this.fileName,
    this.contentType,
    this.size,
    this.contentUrl,
    this.expiresAtUtc,
  });

  final String id;
  final String documentType;
  final String? mediaAssetId;
  final String status;
  final String? reviewNote;
  final String? fileName;
  final String? contentType;
  final int? size;
  final String? contentUrl;
  final DateTime? expiresAtUtc;

  bool get isApproved => status.toLowerCase() == 'approved';

  factory MerchantVerificationDocument.fromJson(CommerceJson json) =>
      MerchantVerificationDocument(
        id: _text(json, 'id'),
        documentType: _text(json, 'documentType'),
        mediaAssetId: _value(json, 'mediaAssetId')?.toString(),
        status: _text(json, 'status'),
        reviewNote: _value(json, 'reviewNote')?.toString(),
        fileName: _value(json, 'fileName')?.toString(),
        contentType: _value(json, 'contentType')?.toString(),
        size: _int(json, 'size'),
        contentUrl: _value(json, 'contentUrl')?.toString(),
        expiresAtUtc: _date(json, 'expiresAtUtc'),
      );
}

class MerchantVerificationProfile {
  const MerchantVerificationProfile({
    required this.id,
    required this.businessType,
    required this.businessName,
    required this.countryCode,
    required this.city,
    required this.addressLine,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.status,
    required this.submissionVersion,
    this.legalName,
    this.registrationNumber,
    this.taxNumber,
    this.websiteUrl,
    this.description,
    this.submittedAtUtc,
    this.reviewedAtUtc,
    this.reviewNote,
    this.documents = const [],
  });

  final String id;
  final String businessType;
  final String businessName;
  final String? legalName;
  final String countryCode;
  final String city;
  final String addressLine;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String? registrationNumber;
  final String? taxNumber;
  final String? websiteUrl;
  final String? description;
  final String status;
  final int submissionVersion;
  final DateTime? submittedAtUtc;
  final DateTime? reviewedAtUtc;
  final String? reviewNote;
  final List<MerchantVerificationDocument> documents;

  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isWaiting =>
      const {'submitted', 'underreview'}.contains(status.toLowerCase());
  bool get requiresInformation => status.toLowerCase() == 'requiresinformation';

  factory MerchantVerificationProfile.fromJson(CommerceJson json) =>
      MerchantVerificationProfile(
        id: _text(json, 'id'),
        businessType: _text(json, 'businessType'),
        businessName: _text(json, 'businessName'),
        legalName: _value(json, 'legalName')?.toString(),
        countryCode: _text(json, 'countryCode'),
        city: _text(json, 'city'),
        addressLine: _text(json, 'addressLine'),
        contactName: _text(json, 'contactName'),
        contactEmail: _text(json, 'contactEmail'),
        contactPhone: _text(json, 'contactPhone'),
        registrationNumber: _value(json, 'registrationNumber')?.toString(),
        taxNumber: _value(json, 'taxNumber')?.toString(),
        websiteUrl: _value(json, 'websiteUrl')?.toString(),
        description: _value(json, 'description')?.toString(),
        status: _text(json, 'status'),
        submissionVersion: _int(json, 'submissionVersion') ?? 1,
        submittedAtUtc: _date(json, 'submittedAtUtc'),
        reviewedAtUtc: _date(json, 'reviewedAtUtc'),
        reviewNote: _value(json, 'reviewNote')?.toString(),
        documents: commerceJsonList(
          _value(json, 'documents'),
          label: 'Merchant verification documents',
        ).map(MerchantVerificationDocument.fromJson).toList(growable: false),
      );
}

class DeliveryDriverDocumentInput {
  const DeliveryDriverDocumentInput({
    required this.mediaAssetId,
    required this.documentType,
    this.documentNumber,
    this.expiresAtUtc,
  });

  final String mediaAssetId;
  final String documentType;
  final String? documentNumber;
  final DateTime? expiresAtUtc;

  CommerceJson toJson() => {
    'mediaAssetId': mediaAssetId,
    'documentType': documentType,
    if (documentNumber != null && documentNumber!.trim().isNotEmpty)
      'documentNumber': documentNumber!.trim(),
    if (expiresAtUtc != null)
      'expiresAtUtc': expiresAtUtc!.toUtc().toIso8601String(),
  };
}

class DeliveryDriverDocument {
  const DeliveryDriverDocument({
    required this.id,
    required this.documentType,
    this.mediaAssetId,
    required this.status,
    this.reviewNote,
    this.fileName,
    this.contentType,
    this.size,
    this.contentUrl,
    this.expiresAtUtc,
  });

  final String id;
  final String documentType;
  final String? mediaAssetId;
  final String status;
  final String? reviewNote;
  final String? fileName;
  final String? contentType;
  final int? size;
  final String? contentUrl;
  final DateTime? expiresAtUtc;

  factory DeliveryDriverDocument.fromJson(CommerceJson json) =>
      DeliveryDriverDocument(
        id: _text(json, 'id'),
        documentType: _text(json, 'documentType'),
        mediaAssetId: _value(json, 'mediaAssetId')?.toString(),
        status: _text(json, 'status'),
        reviewNote: _value(json, 'reviewNote')?.toString(),
        fileName: _value(json, 'fileName')?.toString(),
        contentType: _value(json, 'contentType')?.toString(),
        size: _int(json, 'size'),
        contentUrl: _value(json, 'contentUrl')?.toString(),
        expiresAtUtc: _date(json, 'expiresAtUtc'),
      );
}

class DeliveryDriverProfile {
  const DeliveryDriverProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.vehicleType,
    required this.status,
    required this.availabilityStatus,
    required this.createdAt,
    this.vehiclePlateNumber,
    this.licenseNumber,
    this.licenseExpiresAtUtc,
    this.documents = const [],
  });

  final String id;
  final String fullName;
  final String phone;
  final String vehicleType;
  final String? vehiclePlateNumber;
  final String? licenseNumber;
  final DateTime? licenseExpiresAtUtc;
  final String status;
  final String availabilityStatus;
  final DateTime? createdAt;
  final List<DeliveryDriverDocument> documents;

  bool get isApproved => status.toLowerCase() == 'approved';

  factory DeliveryDriverProfile.fromJson(CommerceJson json) =>
      DeliveryDriverProfile(
        id: _text(json, 'id'),
        fullName: _text(json, 'fullName'),
        phone: _text(json, 'phone'),
        vehicleType: _text(json, 'vehicleType'),
        vehiclePlateNumber: _value(json, 'vehiclePlateNumber')?.toString(),
        licenseNumber: _value(json, 'licenseNumber')?.toString(),
        licenseExpiresAtUtc: _date(json, 'licenseExpiresAtUtc'),
        status: _text(json, 'status'),
        availabilityStatus: _text(json, 'availabilityStatus'),
        createdAt: _date(json, 'createdAt'),
        documents: commerceJsonList(
          _value(json, 'documents'),
          label: 'Delivery-driver documents',
        ).map(DeliveryDriverDocument.fromJson).toList(growable: false),
      );
}

class AvailableDeliveryDriver {
  const AvailableDeliveryDriver({
    required this.id,
    required this.fullName,
    required this.vehicleType,
    required this.availabilityStatus,
    this.vehiclePlateNumber,
  });

  final String id;
  final String fullName;
  final String vehicleType;
  final String? vehiclePlateNumber;
  final String availabilityStatus;

  factory AvailableDeliveryDriver.fromJson(CommerceJson json) =>
      AvailableDeliveryDriver(
        id: _text(json, 'id'),
        fullName: _text(json, 'fullName'),
        vehicleType: _text(json, 'vehicleType'),
        vehiclePlateNumber: _value(json, 'vehiclePlateNumber')?.toString(),
        availabilityStatus: _text(json, 'availabilityStatus'),
      );
}

class DeliveryAssignment {
  const DeliveryAssignment({
    required this.id,
    required this.shipmentId,
    required this.merchantOrderId,
    required this.shipmentStatus,
    required this.assignmentStatus,
    this.carrier = '',
    required this.assignedAtUtc,
    this.trackingNumber,
    this.respondedAtUtc,
    this.notes,
    this.driverId,
    this.driverName,
  });

  final String id;
  final String shipmentId;
  final String merchantOrderId;
  final String shipmentStatus;
  final String assignmentStatus;
  final String carrier;
  final String? trackingNumber;
  final DateTime? assignedAtUtc;
  final DateTime? respondedAtUtc;
  final String? notes;
  final String? driverId;
  final String? driverName;

  factory DeliveryAssignment.fromJson(CommerceJson json) => DeliveryAssignment(
    id: _text(json, 'id'),
    shipmentId: _text(json, 'shipmentId'),
    merchantOrderId: _text(json, 'merchantOrderId'),
    shipmentStatus: _text(json, 'shipmentStatus'),
    assignmentStatus: _text(json, 'assignmentStatus'),
    carrier: _text(json, 'carrier'),
    trackingNumber: _value(json, 'trackingNumber')?.toString(),
    assignedAtUtc: _date(json, 'assignedAtUtc'),
    respondedAtUtc: _date(json, 'respondedAtUtc'),
    notes: _value(json, 'notes')?.toString(),
    driverId: _value(json, 'driverId')?.toString(),
    driverName: _value(json, 'driverName')?.toString(),
  );
}
