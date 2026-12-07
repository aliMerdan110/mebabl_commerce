import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:mebabl_core/mebabl_core.dart';

import 'package:mebabl_commerce/models/commerce_advanced_models.dart';
import 'package:mebabl_commerce/models/commerce_review_media_input.dart';
import 'package:mebabl_commerce/src/mebabl_commerce_service.dart';

/// Typed SDK operations for payments, returns, shipping, finance and reviews.
///
/// Customer-facing calls use the signed-in Application User JWT. Store
/// operations still pass through backend membership/permission checks. The
/// Developer Console must use its own Developer JWT and must not call these
/// methods to perform platform-wide administration.
extension MebablCommerceAdvancedService on MebablCommerceService {
  static const String _commerce = '/api/sdk/commerce';
  static const String _catalog = '/api/sdk/commerce/catalog';
  static const String _shipping = '/api/sdk/commerce/shipping';
  static const String _finance = '/api/sdk/commerce/finance';
  static const String _reviews = '/api/sdk/commerce/reviews';
  static const String _marketplace = '/api/sdk/commerce/marketplace';

  // ---------------------------------------------------------------------------
  // Storefront: promotions, product variants and short videos
  // ---------------------------------------------------------------------------

  Future<List<StorefrontPromotion>> getStorePromotions(String storeId) async {
    _requireCommerceId(storeId, 'storeId');
    final response = await core.http.get(
      '$_catalog/stores/${Uri.encodeComponent(storeId)}/promotions',
      authMode: MebablAuthMode.application,
    );
    return commerceJsonList(response.data, label: 'Store promotions')
        .map(StorefrontPromotion.fromJson)
        .toList(growable: false);
  }

  Future<ProductVariantCatalog> getProductVariants(String productId) async {
    _requireCommerceId(productId, 'productId');
    final response = await core.http.get(
      '$_catalog/products/${Uri.encodeComponent(productId)}/variants',
      authMode: MebablAuthMode.application,
    );
    return ProductVariantCatalog.fromJson(
      commerceJsonMap(response.data, label: 'Product variants'),
    );
  }

  Future<List<StorefrontProductVideo>> getProductVideos(
    String productId,
  ) async {
    _requireCommerceId(productId, 'productId');
    final response = await core.http.get(
      '$_catalog/products/${Uri.encodeComponent(productId)}/videos',
      authMode: MebablAuthMode.application,
    );
    return commerceJsonList(response.data, label: 'Product videos')
        .map(StorefrontProductVideo.fromJson)
        .toList(growable: false);
  }

  /// Builds the range-enabled public product-video content URL.
  String getProductVideoContentUrl({
    required String productId,
    required String mediaAssetId,
  }) =>
      _productVideoUrl(productId, mediaAssetId, 'content');

  /// Builds the public product-video poster URL.
  String getProductVideoPosterUrl({
    required String productId,
    required String mediaAssetId,
  }) =>
      _productVideoUrl(productId, mediaAssetId, 'poster');

  String _productVideoUrl(String productId, String mediaAssetId, String kind) {
    _requireCommerceId(productId, 'productId');
    _requireCommerceId(mediaAssetId, 'mediaAssetId');
    final base = core.config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base$_catalog/products/${Uri.encodeComponent(productId)}'
        '/videos/${Uri.encodeComponent(mediaAssetId)}/$kind';
  }

  // ---------------------------------------------------------------------------
  // Payment lifecycle, refunds, returns, exchanges and settlements
  // ---------------------------------------------------------------------------

  Future<List<CommercePaymentProvider>> getPaymentProviders() async {
    final response = await core.http.get(
      '$_commerce/payment-providers',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Payment providers')
        .map(CommercePaymentProvider.fromJson)
        .toList(growable: false);
  }

  Future<CommercePaymentSession> createPaymentSession({
    required String orderId,
    required String provider,
    required String idempotencyKey,
  }) async {
    _requireCommerceId(orderId, 'orderId');
    _requireText(provider, 'provider', maxLength: 80);
    _requireText(idempotencyKey, 'idempotencyKey', maxLength: 100);
    final response = await core.http.post(
      '$_commerce/orders/${Uri.encodeComponent(orderId)}/payment-sessions',
      data: {'provider': provider.trim(), 'idempotencyKey': idempotencyKey.trim()},
      authMode: MebablAuthMode.user,
    );
    return CommercePaymentSession.fromJson(
      commerceJsonMap(response.data, label: 'Payment session'),
    );
  }

  Future<List<CommerceJson>> getPaymentAttempts(String orderId) async {
    _requireCommerceId(orderId, 'orderId');
    final response = await core.http.get(
      '$_commerce/orders/${Uri.encodeComponent(orderId)}/payment-attempts',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Payment attempts');
  }

  Future<List<CommerceJson>> getMyRefunds({
    int page = 1,
    int pageSize = 30,
  }) async {
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_commerce/refunds/mine',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Customer refunds');
  }

  Future<List<CommerceJson>> getStoreRefunds({
    required String storeId,
    int page = 1,
    int pageSize = 30,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_commerce/stores/${Uri.encodeComponent(storeId)}/refunds',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Store refunds');
  }

  Future<CommerceJson> requestRefund({
    required String merchantOrderId,
    required num amount,
    required String reason,
    required String idempotencyKey,
  }) async {
    _requireCommerceId(merchantOrderId, 'merchantOrderId');
    _requirePositiveAmount(amount, 'amount');
    _requireText(reason, 'reason', maxLength: 500);
    _requireText(idempotencyKey, 'idempotencyKey', maxLength: 100);
    final response = await core.http.post(
      '$_commerce/merchant-orders/${Uri.encodeComponent(merchantOrderId)}/refunds',
      data: {
        'amount': amount,
        'reason': reason.trim(),
        'idempotencyKey': idempotencyKey.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Refund request');
  }

  Future<void> retryProviderRefund(String refundId) async {
    _requireCommerceId(refundId, 'refundId');
    await core.http.post(
      '$_commerce/refunds/${Uri.encodeComponent(refundId)}/retry-provider',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> completeManualRefund({
    required String refundId,
    required String receiptReference,
  }) async {
    _requireCommerceId(refundId, 'refundId');
    _requireText(receiptReference, 'receiptReference', maxLength: 200);
    await core.http.post(
      '$_commerce/refunds/${Uri.encodeComponent(refundId)}/complete-manual',
      data: {'receiptReference': receiptReference.trim()},
      authMode: MebablAuthMode.user,
    );
  }

  Future<CommerceJson> requestReturnRefund({
    required String returnId,
    required String idempotencyKey,
  }) async {
    _requireCommerceId(returnId, 'returnId');
    _requireText(idempotencyKey, 'idempotencyKey', maxLength: 100);
    final response = await core.http.post(
      '$_commerce/returns/${Uri.encodeComponent(returnId)}/refund',
      data: {'idempotencyKey': idempotencyKey.trim()},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Return refund');
  }

  Future<CommerceJson> requestExchangeAdjustmentRefund({
    required String exchangeId,
    required String idempotencyKey,
  }) async {
    _requireCommerceId(exchangeId, 'exchangeId');
    _requireText(idempotencyKey, 'idempotencyKey', maxLength: 100);
    final response = await core.http.post(
      '$_commerce/exchanges/${Uri.encodeComponent(exchangeId)}/refund-adjustment',
      data: {'idempotencyKey': idempotencyKey.trim()},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Exchange adjustment refund');
  }

  Future<CommerceJson> requestReturn({
    required String merchantOrderId,
    required String reason,
    required String resolution,
    required List<CommerceJson> items,
    String? customerNotes,
  }) async {
    _requireCommerceId(merchantOrderId, 'merchantOrderId');
    _requireText(reason, 'reason', maxLength: 300);
    if (reason.trim().length < 3) {
      throw ArgumentError.value(reason, 'reason', 'Return reason must contain at least 3 characters.');
    }
    final normalizedResolution = resolution.trim();
    if (!const {'Refund', 'Exchange'}.contains(normalizedResolution)) {
      throw ArgumentError.value(
        resolution,
        'resolution',
        'Resolution must be Refund or Exchange.',
      );
    }
    if (customerNotes != null && customerNotes.length > 1000) {
      throw ArgumentError.value(customerNotes.length, 'customerNotes', 'Customer notes cannot exceed 1000 characters.');
    }
    if (items.isEmpty || items.length > 50) {
      throw ArgumentError.value(items.length, 'items', 'Provide 1–50 return lines.');
    }
    final lineIds = <String>{};
    for (final item in items) {
      final orderItemId = item['orderItemId']?.toString() ?? '';
      _requireCommerceId(orderItemId, 'items.orderItemId');
      if (!lineIds.add(orderItemId)) {
        throw ArgumentError('A return cannot contain the same order line more than once.');
      }
      final quantity = item['quantity'];
      if (quantity is! int || quantity < 1 || quantity > 1000) {
        throw ArgumentError('Each return line quantity must be between 1 and 1000.');
      }
      _requireText(item['reason']?.toString() ?? '', 'items.reason', maxLength: 300);
    }
    final response = await core.http.post(
      '$_commerce/merchant-orders/${Uri.encodeComponent(merchantOrderId)}/returns',
      data: {
        'reason': reason.trim(),
        'resolution': normalizedResolution,
        'items': items,
        if (customerNotes != null && customerNotes.trim().isNotEmpty)
          'customerNotes': customerNotes.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Return request');
  }

  Future<List<CommerceJson>> getMyReturns({
    int page = 1,
    int pageSize = 30,
  }) async {
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_commerce/returns/mine',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Customer returns');
  }

  Future<List<CommerceJson>> getStoreReturns({
    required String storeId,
    int page = 1,
    int pageSize = 30,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_commerce/stores/${Uri.encodeComponent(storeId)}/returns',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Store returns');
  }

  Future<void> reviewReturn({
    required String returnId,
    required bool approve,
    String? merchantNotes,
  }) async {
    _requireCommerceId(returnId, 'returnId');
    await core.http.put(
      '$_commerce/returns/${Uri.encodeComponent(returnId)}/review',
      data: {
        'approve': approve,
        if (merchantNotes != null && merchantNotes.trim().isNotEmpty)
          'merchantNotes': merchantNotes.trim(),
      },
      authMode: MebablAuthMode.user,
    );
  }

  /// Records the physical receipt of every line in an approved return.
  /// Each line must be represented exactly once and received quantity must
  /// match the quantity approved by the backend.
  Future<void> markReturnReceived({
    required String returnId,
    required List<CommerceReturnReceiptItemInput> items,
    String? merchantNotes,
  }) async {
    _requireCommerceId(returnId, 'returnId');
    if (items.isEmpty || items.length > 50) {
      throw ArgumentError('A return receipt must contain 1–50 lines.');
    }
    if ((merchantNotes?.length ?? 0) > 1000) {
      throw ArgumentError.value(merchantNotes, 'merchantNotes');
    }
    final ids = <String>{};
    for (final item in items) {
      _requireCommerceId(item.returnItemId, 'items.returnItemId');
      if (!ids.add(item.returnItemId.trim())) {
        throw ArgumentError('A return receipt cannot repeat a return item.');
      }
      if (item.receivedQuantity <= 0) {
        throw ArgumentError.value(item.receivedQuantity, 'items.receivedQuantity');
      }
      _requireText(item.receivedCondition, 'items.receivedCondition', maxLength: 40);
    }
    await core.http.put(
      '$_commerce/returns/${Uri.encodeComponent(returnId)}/received',
      data: {
        'items': items.map((item) => item.toJson()).toList(growable: false),
        if (merchantNotes != null && merchantNotes.trim().isNotEmpty)
          'merchantNotes': merchantNotes.trim(),
      },
      authMode: MebablAuthMode.user,
    );
  }

  /// Resolves one received, quarantined return line after inspection.
  Future<void> resolveReturnQuarantine({
    required String returnItemId,
    required ReturnInventoryResolution resolution,
  }) async {
    _requireCommerceId(returnItemId, 'returnItemId');
    await core.http.post(
      '$_commerce/return-items/${Uri.encodeComponent(returnItemId)}/resolve-quarantine',
      data: {'resolution': resolution.wireValue},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> linkExchangeReplacementOrder({
    required String exchangeId,
    required String replacementMerchantOrderId,
  }) async {
    _requireCommerceId(exchangeId, 'exchangeId');
    _requireCommerceId(replacementMerchantOrderId, 'replacementMerchantOrderId');
    await core.http.put(
      '$_commerce/exchanges/${Uri.encodeComponent(exchangeId)}/replacement-order',
      data: {'replacementMerchantOrderId': replacementMerchantOrderId},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> confirmExchangeAdjustmentPayment(String exchangeId) async {
    _requireCommerceId(exchangeId, 'exchangeId');
    await core.http.post(
      '$_commerce/exchanges/${Uri.encodeComponent(exchangeId)}/confirm-adjustment-payment',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> completeExchange(String exchangeId) async {
    _requireCommerceId(exchangeId, 'exchangeId');
    await core.http.post(
      '$_commerce/exchanges/${Uri.encodeComponent(exchangeId)}/complete',
      authMode: MebablAuthMode.user,
    );
  }

  Future<CommerceJson> importSettlement({
    required String storeId,
    required String provider,
    required String providerSettlementReference,
    required String currency,
    required DateTime periodStartUtc,
    required DateTime periodEndUtc,
    required num grossAmount,
    required num feesAmount,
    required num netAmount,
    required List<CommerceJson> entries,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _requireText(provider, 'provider', maxLength: 80);
    _requireText(providerSettlementReference, 'providerSettlementReference', maxLength: 160);
    _requireCurrency(currency);
    if (periodEndUtc.isBefore(periodStartUtc)) {
      throw ArgumentError('periodEndUtc must be after periodStartUtc.');
    }
    if (grossAmount < 0 || feesAmount < 0 || netAmount < 0) {
      throw ArgumentError('Settlement amounts cannot be negative.');
    }
    final response = await core.http.post(
      '$_commerce/stores/${Uri.encodeComponent(storeId)}/settlements',
      data: {
        'provider': provider.trim(),
        'providerSettlementReference': providerSettlementReference.trim(),
        'currency': currency.trim().toUpperCase(),
        'periodStartUtc': periodStartUtc.toUtc().toIso8601String(),
        'periodEndUtc': periodEndUtc.toUtc().toIso8601String(),
        'grossAmount': grossAmount,
        'feesAmount': feesAmount,
        'netAmount': netAmount,
        'entries': entries,
      },
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Settlement import');
  }

  Future<List<CommerceJson>> getSettlements({
    required String storeId,
    int page = 1,
    int pageSize = 30,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_commerce/stores/${Uri.encodeComponent(storeId)}/settlements',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Store settlements');
  }

  // ---------------------------------------------------------------------------
  // Shipping, quotes, shipment lifecycle and proof of delivery
  // ---------------------------------------------------------------------------

  Future<List<CommerceJson>> getShippingCarriers() async {
    final response = await core.http.get(
      '$_shipping/carriers',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Shipping carriers');
  }

  Future<List<CommerceJson>> getShippingZones(String storeId) async {
    _requireCommerceId(storeId, 'storeId');
    final response = await core.http.get(
      '$_shipping/stores/${Uri.encodeComponent(storeId)}/zones',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Shipping zones');
  }

  Future<String> createShippingCarrier({
    required String code,
    required String name,
    String carrierType = 'Local',
    String? countryCode,
    String? websiteUrl,
    String? apiBaseUrl,
    bool supportsLabels = false,
    bool supportsTracking = true,
    bool supportsCashOnDelivery = false,
    String? webhookToken,
  }) async {
    _requireText(code, 'code', maxLength: 48);
    _requireText(name, 'name', maxLength: 160);
    if (!const {'Local', 'International', 'Regional'}.contains(carrierType)) {
      throw ArgumentError.value(carrierType, 'carrierType');
    }
    if (countryCode != null && countryCode.trim().length != 2) {
      throw ArgumentError.value(countryCode, 'countryCode');
    }
    final response = await core.http.post(
      '$_shipping/carriers',
      data: {
        'code': code.trim(),
        'name': name.trim(),
        'carrierType': carrierType,
        if (countryCode != null) 'countryCode': countryCode.trim().toUpperCase(),
        if (websiteUrl != null) 'websiteUrl': websiteUrl.trim(),
        if (apiBaseUrl != null) 'apiBaseUrl': apiBaseUrl.trim(),
        'supportsLabels': supportsLabels,
        'supportsTracking': supportsTracking,
        'supportsCashOnDelivery': supportsCashOnDelivery,
        if (webhookToken != null && webhookToken.isNotEmpty)
          'webhookToken': webhookToken,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Shipping carrier');
  }

  Future<void> configureStoreCarrier({
    required String storeId,
    required String carrierId,
    required bool isEnabled,
    String? externalAccountReference,
    String? settingsJson,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _requireCommerceId(carrierId, 'carrierId');
    if ((externalAccountReference?.length ?? 0) > 200 ||
        (settingsJson?.length ?? 0) > 8000) {
      throw ArgumentError('Carrier settings exceed the backend limits.');
    }
    if (settingsJson != null && settingsJson.trim().isNotEmpty) {
      try {
        jsonDecode(settingsJson);
      } on FormatException {
        throw ArgumentError.value(settingsJson, 'settingsJson', 'Must be valid JSON.');
      }
    }
    await core.http.put(
      '$_shipping/stores/${Uri.encodeComponent(storeId)}/carriers/${Uri.encodeComponent(carrierId)}',
      data: {
        'isEnabled': isEnabled,
        if (externalAccountReference != null)
          'externalAccountReference': externalAccountReference,
        if (settingsJson != null) 'settingsJson': settingsJson,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> createShippingZone({
    required String storeId,
    required String name,
    required List<String> countryCodes,
    List<String>? regions,
    List<String>? cities,
    int priority = 0,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _requireText(name, 'name', maxLength: 120);
    if (countryCodes.isEmpty || countryCodes.length > 100 ||
        countryCodes.any((x) => x.trim().length != 2) ||
        (regions?.length ?? 0) > 200 || (cities?.length ?? 0) > 500 ||
        (regions?.any((x) => x.trim().isEmpty || x.trim().length > 100) ?? false) ||
        (cities?.any((x) => x.trim().isEmpty || x.trim().length > 100) ?? false)) {
      throw ArgumentError('Shipping zone values exceed the backend limits.');
    }
    final response = await core.http.post(
      '$_shipping/stores/${Uri.encodeComponent(storeId)}/zones',
      data: {
        'name': name.trim(),
        'countryCodes': countryCodes.map((x) => x.trim().toUpperCase()).toList(),
        if (regions != null) 'regions': regions,
        if (cities != null) 'cities': cities,
        'priority': priority,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Shipping zone');
  }

  Future<String> createShippingRate({
    required String zoneId,
    required String name,
    required int minimumWeightGrams,
    int? maximumWeightGrams,
    required num baseAmount,
    num perKilogramAmount = 0,
    required String currency,
    num? freeShippingThreshold,
    int estimatedDaysMinimum = 1,
    int estimatedDaysMaximum = 7,
  }) async {
    _requireCommerceId(zoneId, 'zoneId');
    _requireText(name, 'name', maxLength: 120);
    _requireCurrency(currency);
    if (minimumWeightGrams < 0 ||
        (maximumWeightGrams != null && maximumWeightGrams < minimumWeightGrams) ||
        baseAmount < 0 || perKilogramAmount < 0 ||
        (freeShippingThreshold != null && freeShippingThreshold < 0) ||
        estimatedDaysMinimum < 0 || estimatedDaysMaximum < estimatedDaysMinimum ||
        currency.trim().length != 3 ||
        !RegExp(r'^[A-Za-z]{3}$').hasMatch(currency.trim())) {
      throw ArgumentError('Shipping rate values are invalid.');
    }
    final response = await core.http.post(
      '$_shipping/zones/${Uri.encodeComponent(zoneId)}/rates',
      data: {
        'name': name.trim(),
        'minimumWeightGrams': minimumWeightGrams,
        'maximumWeightGrams': maximumWeightGrams,
        'baseAmount': baseAmount,
        'perKilogramAmount': perKilogramAmount,
        'currency': currency.trim().toUpperCase(),
        'freeShippingThreshold': freeShippingThreshold,
        'estimatedDaysMinimum': estimatedDaysMinimum,
        'estimatedDaysMaximum': estimatedDaysMaximum,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Shipping rate');
  }

  Future<List<CommerceJson>> getShippingQuote({
    required String storeId,
    required String countryCode,
    required int weightGrams,
    required num subtotal,
    String? region,
    String? city,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    if (countryCode.trim().length != 2 || weightGrams < 0 || subtotal < 0) {
      throw ArgumentError('Shipping destination, weight or subtotal is invalid.');
    }
    final response = await core.http.get(
      '$_shipping/quote',
      queryParameters: {
        'storeId': storeId,
        'countryCode': countryCode.trim().toUpperCase(),
        if (region != null && region.trim().isNotEmpty) 'region': region.trim(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        'weightGrams': weightGrams,
        'subtotal': subtotal,
      },
      // The shipping controller also requires an authenticated Application User.
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Shipping quote');
  }

  /// Creates a shipment for a merchant order. The backend checks the caller's
  /// store membership and fulfillment permissions.
  Future<String> createShipment({
    required String merchantOrderId,
    String? carrierId,
    String? carrierName,
    String? trackingNumber,
    String? trackingUrl,
    int? weightGrams,
    DateTime? scheduledDeliveryAtUtc,
  }) async {
    _requireCommerceId(merchantOrderId, 'merchantOrderId');
    final normalizedCarrierName = carrierName?.trim();
    if ((carrierId == null || carrierId.trim().isEmpty) &&
        (normalizedCarrierName == null || normalizedCarrierName.isEmpty)) {
      throw ArgumentError('Provide either carrierId or carrierName.');
    }
    if (carrierId != null && carrierId.trim().isNotEmpty) {
      _requireCommerceId(carrierId, 'carrierId');
    }
    if (weightGrams != null && weightGrams < 0) {
      throw ArgumentError.value(weightGrams, 'weightGrams');
    }
    if (scheduledDeliveryAtUtc != null &&
        !scheduledDeliveryAtUtc.isAfter(DateTime.now())) {
      throw ArgumentError.value(
        scheduledDeliveryAtUtc,
        'scheduledDeliveryAtUtc',
        'Scheduled delivery must be in the future.',
      );
    }
    final response = await core.http.post(
      '$_shipping/shipments',
      data: {
        'merchantOrderId': merchantOrderId,
        'carrierId': carrierId,
        'carrierName': normalizedCarrierName ?? '',
        if (trackingNumber != null && trackingNumber.trim().isNotEmpty)
          'trackingNumber': trackingNumber.trim(),
        if (trackingUrl != null && trackingUrl.trim().isNotEmpty)
          'trackingUrl': trackingUrl.trim(),
        if (weightGrams != null) 'weightGrams': weightGrams,
        if (scheduledDeliveryAtUtc != null)
          'scheduledDeliveryAtUtc':
              scheduledDeliveryAtUtc.toUtc().toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Shipment');
  }

  Future<CommerceJson> getShipmentTracking(String shipmentId) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    final response = await core.http.get(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/tracking',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonMap(response.data, label: 'Shipment tracking');
  }

  Future<void> setShipmentLabel({
    required String shipmentId,
    String? carrierShipmentReference,
    String? labelUrl,
    String? labelStorageFileId,
  }) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    await core.http.put(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/label',
      data: {
        if (carrierShipmentReference != null)
          'carrierShipmentReference': carrierShipmentReference,
        if (labelUrl != null) 'labelUrl': labelUrl,
        if (labelStorageFileId != null) 'labelStorageFileId': labelStorageFileId,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> rescheduleShipment({
    required String shipmentId,
    required DateTime newDeliveryAtUtc,
    String? reason,
  }) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    await core.http.put(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/schedule',
      data: {
        'newDeliveryAtUtc': newDeliveryAtUtc.toUtc().toIso8601String(),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> failShipment({
    required String shipmentId,
    required String reason,
  }) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    _requireText(reason, 'reason', maxLength: 1000);
    await core.http.put(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/failed',
      data: {'reason': reason.trim()},
      authMode: MebablAuthMode.user,
    );
  }

  /// Creates an OTP for an assigned courier/store member. The backend does
  /// not expose the generated OTP to anonymous or customer sessions.
  Future<String> createDeliveryOtp({
    required String shipmentId,
    int lifetimeMinutes = 15,
  }) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    if (lifetimeMinutes < 1 || lifetimeMinutes > 60) {
      throw ArgumentError.value(lifetimeMinutes, 'lifetimeMinutes');
    }
    final response = await core.http.post(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/delivery-otp',
      data: {'lifetimeMinutes': lifetimeMinutes},
      authMode: MebablAuthMode.user,
    );
    final payload = commerceJsonMap(response.data, label: 'Delivery OTP');
    final code = payload['code']?.toString();
    if (code == null || code.isEmpty) {
      throw const FormatException('Delivery OTP response did not contain a code.');
    }
    return code;
  }

  Future<String> completeShipmentDelivery({
    required String shipmentId,
    required String recipientName,
    required String proofType,
    String? otpCode,
    String? evidenceStorageFileId,
    String? signatureStorageFileId,
    num cashCollectedAmount = 0,
    String? notes,
  }) async {
    _requireCommerceId(shipmentId, 'shipmentId');
    _requireText(recipientName, 'recipientName', maxLength: 160);
    if (!const {'OTP', 'Photo', 'Signature', 'PhotoAndSignature'}
        .contains(proofType)) {
      throw ArgumentError.value(proofType, 'proofType');
    }
    if (cashCollectedAmount < 0) {
      throw ArgumentError.value(cashCollectedAmount, 'cashCollectedAmount');
    }
    final response = await core.http.post(
      '$_shipping/shipments/${Uri.encodeComponent(shipmentId)}/delivery-proof',
      data: {
        'recipientName': recipientName.trim(),
        'proofType': proofType,
        if (otpCode != null) 'otpCode': otpCode,
        if (evidenceStorageFileId != null)
          'evidenceStorageFileId': evidenceStorageFileId,
        if (signatureStorageFileId != null)
          'signatureStorageFileId': signatureStorageFileId,
        'cashCollectedAmount': cashCollectedAmount,
        if (notes != null) 'notes': notes,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Delivery proof');
  }

  // ---------------------------------------------------------------------------
  // Tax rules, invoices and credit notes
  // ---------------------------------------------------------------------------

  Future<String> createTaxRule({
    required String name,
    required String countryCode,
    required num ratePercent,
    required bool appliesToShipping,
    required bool pricesIncludeTax,
    String? regionCode,
    required String merchantStoreId,
    String? productCategoryId,
    int priority = 0,
    DateTime? startsAtUtc,
    DateTime? endsAtUtc,
  }) async {
    _requireText(name, 'name', maxLength: 160);
    _requireCommerceId(merchantStoreId, 'merchantStoreId');
    if (countryCode.trim().length != 2 || ratePercent < 0 || ratePercent > 100 ||
        (regionCode?.length ?? 0) > 32 ||
        (endsAtUtc != null && startsAtUtc != null && !endsAtUtc.isAfter(startsAtUtc))) {
      throw ArgumentError('Tax country, region, date range or rate is invalid.');
    }
    final response = await core.http.post(
      '$_finance/tax-rules',
      data: {
        'name': name.trim(),
        'countryCode': countryCode.trim().toUpperCase(),
        'ratePercent': ratePercent,
        'appliesToShipping': appliesToShipping,
        'pricesIncludeTax': pricesIncludeTax,
        if (regionCode != null) 'regionCode': regionCode.trim(),
        'merchantStoreId': merchantStoreId,
        if (productCategoryId != null) 'productCategoryId': productCategoryId,
        'priority': priority,
        if (startsAtUtc != null) 'startsAtUtc': startsAtUtc.toUtc().toIso8601String(),
        if (endsAtUtc != null) 'endsAtUtc': endsAtUtc.toUtc().toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Tax rule');
  }

  Future<CommerceInvoice> createInvoice({
    required String orderId,
    String? merchantOrderId,
    DateTime? dueAtUtc,
  }) async {
    _requireCommerceId(orderId, 'orderId');
    final response = await core.http.post(
      '$_finance/orders/${Uri.encodeComponent(orderId)}/invoices',
      data: {
        if (merchantOrderId != null) 'merchantOrderId': merchantOrderId,
        if (dueAtUtc != null) 'dueAtUtc': dueAtUtc.toUtc().toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return CommerceInvoice.fromJson(
      commerceJsonMap(response.data, label: 'Invoice'),
    );
  }

  Future<List<CommerceInvoice>> getOrderInvoices(String orderId) async {
    _requireCommerceId(orderId, 'orderId');
    final response = await core.http.get(
      '$_finance/orders/${Uri.encodeComponent(orderId)}/invoices',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Order invoices')
        .map(CommerceInvoice.fromJson)
        .toList(growable: false);
  }

  /// Returns the protected PDF endpoint for use by an authenticated downloader.
  ///
  /// This URL requires the current Application User JWT. It is deliberately
  /// not exposed as a public URL; use a downloader that supplies the Core
  /// authentication headers rather than opening it as an anonymous link.
  String getInvoicePdfEndpoint(String invoiceId) {
    _requireCommerceId(invoiceId, 'invoiceId');
    final base = core.config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base$_finance/invoices/${Uri.encodeComponent(invoiceId)}/pdf';
  }

  /// Downloads an authenticated invoice PDF using the shared Core HTTP client.
  /// The response is returned as bytes; no public or anonymous URL is created.
  Future<Uint8List> downloadInvoicePdf(String invoiceId) async {
    _requireCommerceId(invoiceId, 'invoiceId');
    final response = await core.http.get<List<int>>(
      '$_finance/invoices/${Uri.encodeComponent(invoiceId)}/pdf',
      responseType: ResponseType.bytes,
      authMode: MebablAuthMode.user,
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('The invoice PDF response was empty.');
    }
    return Uint8List.fromList(bytes);
  }

  Future<String> createCreditNote({
    required String refundId,
    required String reason,
  }) async {
    _requireCommerceId(refundId, 'refundId');
    _requireText(reason, 'reason', maxLength: 500);
    final response = await core.http.post(
      '$_finance/credit-notes',
      data: {'refundId': refundId, 'reason': reason.trim()},
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Credit note');
  }

  // ---------------------------------------------------------------------------
  // Customer reviews and store moderation (backend decides permissions)
  // ---------------------------------------------------------------------------

  Future<String> createReview({
    required String orderItemId,
    required int rating,
    String? title,
    String? body,
    List<CommerceReviewMediaInput>? mediaInputs,
  }) async {
    _requireCommerceId(orderItemId, 'orderItemId');
    if (rating < 1 || rating > 5) throw ArgumentError.value(rating, 'rating');
    final normalizedMedia = mediaInputs?.map((item) => item.toJson()).toList();
    if ((title?.length ?? 0) > 180 || (body?.length ?? 0) > 5000 ||
        (normalizedMedia?.length ?? 0) > 8) {
      throw ArgumentError('Review title, body or media list exceeds its limit.');
    }
    for (final item in mediaInputs ?? const <CommerceReviewMediaInput>[]) {
      _requireCommerceId(item.storedFileId, 'media.storedFileId');
      if (item.mediaType != 'Image' && item.mediaType != 'Video') {
        throw ArgumentError.value(item.mediaType, 'media.mediaType', 'Media type must be Image or Video.');
      }
    }
    final response = await core.http.post(
      _reviews,
      data: {
        'orderItemId': orderItemId,
        'rating': rating,
        if (title != null) 'title': title,
        if (body != null) 'body': body,
        if (normalizedMedia != null) 'media': normalizedMedia,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Review');
  }

  Future<List<CommerceJson>> getProductReviews({
    required String productId,
    int page = 1,
    int pageSize = 20,
  }) async {
    _requireCommerceId(productId, 'productId');
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '$_reviews/products/${Uri.encodeComponent(productId)}',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.application,
    );
    return commerceJsonList(response.data, label: 'Product reviews');
  }

  Future<CommerceJson> getProductReviewStatistics(String productId) async {
    _requireCommerceId(productId, 'productId');
    final response = await core.http.get(
      '$_reviews/products/${Uri.encodeComponent(productId)}/statistics',
      authMode: MebablAuthMode.application,
    );
    return commerceJsonMap(response.data, label: 'Product review statistics');
  }

  Future<CommerceJson> getStoreReviewStatistics(String storeId) async {
    _requireCommerceId(storeId, 'storeId');
    final response = await core.http.get(
      '$_reviews/stores/${Uri.encodeComponent(storeId)}/statistics',
      authMode: MebablAuthMode.application,
    );
    return commerceJsonMap(response.data, label: 'Store review statistics');
  }

  Future<void> replyToReview({
    required String reviewId,
    required String reply,
  }) async {
    _requireCommerceId(reviewId, 'reviewId');
    _requireText(reply, 'reply', maxLength: 2000);
    await core.http.post(
      '$_reviews/${Uri.encodeComponent(reviewId)}/reply',
      data: {'reply': reply.trim()},
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> reportReview({
    required String reviewId,
    required String reasonCode,
    String? details,
  }) async {
    _requireCommerceId(reviewId, 'reviewId');
    _requireText(reasonCode, 'reasonCode', maxLength: 48);
    final response = await core.http.post(
      '$_reviews/${Uri.encodeComponent(reviewId)}/reports',
      data: {
        'reasonCode': reasonCode.trim(),
        if (details != null) 'details': details.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Review report');
  }

  Future<void> moderateReview({
    required String reviewId,
    required String status,
    String? notes,
  }) async {
    _requireCommerceId(reviewId, 'reviewId');
    _requireText(status, 'status', maxLength: 24);
    await core.http.put(
      '$_reviews/${Uri.encodeComponent(reviewId)}/moderation',
      data: {
        'status': status.trim(),
        if (notes != null) 'notes': notes.trim(),
      },
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Merchant branches, warehouses, suppliers and purchasing
  // ---------------------------------------------------------------------------

  String _merchantOperationsPath(String storeId) {
    _requireCommerceId(storeId, 'storeId');
    return '$_commerce/stores/${Uri.encodeComponent(storeId)}/operations';
  }

  Future<List<CommerceJson>> getMerchantBranches(String storeId) async {
    final response = await core.http.get(
      '${_merchantOperationsPath(storeId)}/branches',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant branches');
  }

  Future<List<CommerceJson>> getMerchantWarehouses(String storeId) async {
    final response = await core.http.get(
      '${_merchantOperationsPath(storeId)}/warehouses',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant warehouses');
  }

  Future<List<CommerceJson>> getMerchantSuppliers(String storeId) async {
    final response = await core.http.get(
      '${_merchantOperationsPath(storeId)}/suppliers',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant suppliers');
  }

  Future<List<CommerceJson>> getMerchantPurchaseOrders({
    required String storeId,
    int page = 1,
    int pageSize = 30,
  }) async {
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '${_merchantOperationsPath(storeId)}/purchase-orders',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant purchase orders');
  }

  Future<List<CommerceJson>> getMerchantAuditLogs({
    required String storeId,
    int page = 1,
    int pageSize = 50,
  }) async {
    _validateCommercePage(page, pageSize);
    final response = await core.http.get(
      '${_merchantOperationsPath(storeId)}/audit-logs',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant audit logs');
  }

  Future<String> createMerchantBranch({
    required String storeId,
    required String name,
    required String addressLine1,
    required String city,
    required String countryCode,
    String? code,
    String? addressLine2,
    String? region,
    String? phone,
  }) async {
    _requireText(name, 'name', maxLength: 160);
    _requireText(addressLine1, 'addressLine1', maxLength: 240);
    _requireText(city, 'city', maxLength: 120);
    if (countryCode.trim().length != 2) throw ArgumentError.value(countryCode, 'countryCode');
    final response = await core.http.post(
      '${_merchantOperationsPath(storeId)}/branches',
      data: {
        'name': name.trim(),
        'addressLine1': addressLine1.trim(),
        'city': city.trim(),
        'countryCode': countryCode.trim().toUpperCase(),
        if (code != null) 'code': code.trim(),
        if (addressLine2 != null) 'addressLine2': addressLine2.trim(),
        if (region != null) 'region': region.trim(),
        if (phone != null) 'phone': phone.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Branch');
  }

  Future<String> createMerchantWarehouse({
    required String storeId,
    required String name,
    required String code,
    String? branchId,
    String? addressJson,
    bool isDefault = false,
  }) async {
    _requireText(name, 'name', maxLength: 160);
    _requireText(code, 'code', maxLength: 80);
    final response = await core.http.post(
      '${_merchantOperationsPath(storeId)}/warehouses',
      data: {
        'name': name.trim(),
        'code': code.trim(),
        if (branchId != null) 'branchId': branchId,
        if (addressJson != null) 'addressJson': addressJson,
        'isDefault': isDefault,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Warehouse');
  }

  Future<String> createMerchantSupplier({
    required String storeId,
    required String name,
    String? contactName,
    String? email,
    String? phone,
    String? taxNumber,
    String? addressJson,
  }) async {
    _requireText(name, 'name', maxLength: 160);
    final response = await core.http.post(
      '${_merchantOperationsPath(storeId)}/suppliers',
      data: {
        'name': name.trim(),
        if (contactName != null) 'contactName': contactName.trim(),
        if (email != null) 'email': email.trim(),
        if (phone != null) 'phone': phone.trim(),
        if (taxNumber != null) 'taxNumber': taxNumber.trim(),
        if (addressJson != null) 'addressJson': addressJson,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Supplier');
  }

  Future<String> createMerchantPurchaseOrder({
    required String storeId,
    required String warehouseId,
    required String supplierId,
    required String currency,
    required List<CommerceJson> items,
    DateTime? expectedAtUtc,
  }) async {
    _requireCommerceId(warehouseId, 'warehouseId');
    _requireCommerceId(supplierId, 'supplierId');
    _requireCurrency(currency);
    if (items.isEmpty || items.length > 500) {
      throw ArgumentError('Purchase order must contain 1–500 lines.');
    }
    for (final item in items) {
      _requireCommerceId(item['productId']?.toString() ?? '', 'items.productId');
      final quantity = item['quantity'];
      final unitCost = item['unitCost'];
      if (quantity is! num || quantity <= 0 || quantity != quantity.truncate()) {
        throw ArgumentError('Purchase order quantities must be positive whole numbers.');
      }
      if (unitCost is! num || unitCost < 0) {
        throw ArgumentError('Purchase order unit costs cannot be negative.');
      }
      final variantId = item['productVariantId'];
      if (variantId != null && variantId.toString().trim().isNotEmpty) {
        _requireCommerceId(variantId.toString(), 'items.productVariantId');
      }
    }
    final response = await core.http.post(
      '${_merchantOperationsPath(storeId)}/purchase-orders',
      data: {
        'warehouseId': warehouseId,
        'supplierId': supplierId,
        'currency': currency.trim().toUpperCase(),
        'items': items,
        if (expectedAtUtc != null)
          'expectedAtUtc': expectedAtUtc.toUtc().toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Purchase order');
  }

  Future<void> receiveMerchantPurchaseOrder({
    required String storeId,
    required String purchaseOrderId,
  }) async {
    _requireCommerceId(purchaseOrderId, 'purchaseOrderId');
    await core.http.post(
      '${_merchantOperationsPath(storeId)}/purchase-orders/${Uri.encodeComponent(purchaseOrderId)}/receive',
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> transferWarehouseInventory({
    required String storeId,
    required String sourceWarehouseId,
    required String destinationWarehouseId,
    required List<CommerceJson> items,
    required String idempotencyKey,
    String? notes,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _requireCommerceId(sourceWarehouseId, 'sourceWarehouseId');
    _requireCommerceId(destinationWarehouseId, 'destinationWarehouseId');
    _requireText(idempotencyKey, 'idempotencyKey', maxLength: 200);
    if (sourceWarehouseId == destinationWarehouseId) {
      throw ArgumentError('Source and destination warehouses must be different.');
    }
    if (items.isEmpty || items.length > 500) {
      throw ArgumentError('Warehouse transfer must contain 1–500 lines.');
    }
    for (final item in items) {
      _requireCommerceId(item['productId']?.toString() ?? '', 'items.productId');
      final quantity = item['quantity'];
      if (quantity is! int || quantity < 1) {
        throw ArgumentError('Warehouse transfer quantities must be positive whole numbers.');
      }
      final variantId = item['productVariantId'];
      if (variantId != null && variantId.toString().trim().isNotEmpty) {
        _requireCommerceId(variantId.toString(), 'items.productVariantId');
      }
    }
    final response = await core.http.post(
      '${_merchantOperationsPath(storeId)}/warehouse-transfers',
      data: {
        'sourceWarehouseId': sourceWarehouseId,
        'destinationWarehouseId': destinationWarehouseId,
        'items': items,
        'idempotencyKey': idempotencyKey.trim(),
        if (notes != null) 'notes': notes,
      },
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Warehouse transfer');
  }

  Future<void> setMerchantRolePermission({
    required String storeId,
    required String role,
    required String permissionCode,
    required bool isAllowed,
  }) async {
    _requireText(role, 'role', maxLength: 40);
    _requireText(permissionCode, 'permissionCode', maxLength: 80);
    await core.http.put(
      '${_merchantOperationsPath(storeId)}/roles/${Uri.encodeComponent(role)}/permissions/${Uri.encodeComponent(permissionCode)}',
      data: {'isAllowed': isAllowed},
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Marketplace discovery, listing submission and customer disputes
  // ---------------------------------------------------------------------------

  Future<List<CommerceJson>> searchMarketplace({
    required String query,
    int page = 1,
    int pageSize = 30,
    String? storeId,
    String? categoryId,
    num? minimumPrice,
    num? maximumPrice,
  }) async {
    _validateCommercePage(page, pageSize);
    _requireText(query, 'query', maxLength: 200);
    if (minimumPrice != null && minimumPrice < 0 ||
        maximumPrice != null && maximumPrice < 0 ||
        minimumPrice != null && maximumPrice != null &&
            minimumPrice > maximumPrice) {
      throw ArgumentError('Marketplace price range is invalid.');
    }
    final response = await core.http.get(
      '$_marketplace/search',
      queryParameters: {
        'query': query.trim(),
        'page': page,
        'pageSize': pageSize,
        if (storeId != null) 'storeId': storeId,
        if (categoryId != null) 'categoryId': categoryId,
        if (minimumPrice != null) 'minimumPrice': minimumPrice,
        if (maximumPrice != null) 'maximumPrice': maximumPrice,
      },
      authMode: MebablAuthMode.application,
    );
    return commerceJsonList(response.data, label: 'Marketplace search');
  }

  Future<void> submitProductListing({
    required String storeId,
    required String productId,
  }) async {
    _requireCommerceId(storeId, 'storeId');
    _requireCommerceId(productId, 'productId');
    await core.http.post(
      '$_marketplace/stores/${Uri.encodeComponent(storeId)}/products/${Uri.encodeComponent(productId)}/submit',
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> openMarketplaceDispute({
    required String merchantOrderId,
    required String reasonCode,
    required String description,
  }) async {
    _requireCommerceId(merchantOrderId, 'merchantOrderId');
    _requireText(reasonCode, 'reasonCode', maxLength: 48);
    _requireText(description, 'description', maxLength: 5000);
    final response = await core.http.post(
      '$_marketplace/merchant-orders/${Uri.encodeComponent(merchantOrderId)}/disputes',
      data: {'reasonCode': reasonCode.trim(), 'description': description.trim()},
      authMode: MebablAuthMode.user,
    );
    return _readCreatedId(response.data, 'Marketplace dispute');
  }

  Future<void> resolveMarketplaceDispute({
    required String disputeId,
    required String status,
    required String resolution,
  }) async {
    _requireCommerceId(disputeId, 'disputeId');
    _requireText(status, 'status', maxLength: 24);
    _requireText(resolution, 'resolution', maxLength: 3000);
    await core.http.put(
      '$_marketplace/disputes/${Uri.encodeComponent(disputeId)}',
      data: {'status': status.trim(), 'resolution': resolution.trim()},
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Merchant analytics
  // ---------------------------------------------------------------------------

  Future<CommerceAnalyticsDashboard> getAnalyticsDashboard({
    required DateTime fromUtc,
    required DateTime toUtc,
    String? storeId,
    int topProducts = 10,
  }) async {
    if (!toUtc.isAfter(fromUtc)) {
      throw ArgumentError('toUtc must be later than fromUtc.');
    }
    if (toUtc.difference(fromUtc) > const Duration(days: 366)) {
      throw ArgumentError('Analytics date range cannot exceed 366 days.');
    }
    if (topProducts < 1 || topProducts > 100) {
      throw ArgumentError.value(topProducts, 'topProducts');
    }
    final response = await core.http.get(
      '$_commerce/analytics/dashboard',
      queryParameters: {
        'fromUtc': fromUtc.toUtc().toIso8601String(),
        'toUtc': toUtc.toUtc().toIso8601String(),
        if (storeId != null) 'storeId': storeId,
        'topProducts': topProducts,
      },
      authMode: MebablAuthMode.user,
    );
    return CommerceAnalyticsDashboard.fromJson(
      commerceJsonMap(response.data, label: 'Commerce analytics'),
    );
  }
}

void _requireCommerceId(String value, String name) {
  if (value.trim().isEmpty) throw ArgumentError.value(value, name);
}

void _requireText(String value, String name, {required int maxLength}) {
  if (value.trim().isEmpty || value.trim().length > maxLength) {
    throw ArgumentError.value(value, name);
  }
}

void _requireCurrency(String currency) {
  if (currency.trim().length != 3) throw ArgumentError.value(currency, 'currency');
}

void _requirePositiveAmount(num amount, String name) {
  if (amount <= 0) throw ArgumentError.value(amount, name);
}

void _validateCommercePage(int page, int pageSize) {
  if (page < 1) throw ArgumentError.value(page, 'page');
  if (pageSize < 1 || pageSize > 100) {
    throw ArgumentError.value(pageSize, 'pageSize');
  }
}

String _readCreatedId(Object? response, String label) {
  final json = commerceJsonMap(response, label: '$label creation');
  final id = json['id'] ?? json['Id'];
  if (id == null || id.toString().trim().isEmpty) {
    throw FormatException('$label creation did not return an ID.');
  }
  return id.toString();
}
