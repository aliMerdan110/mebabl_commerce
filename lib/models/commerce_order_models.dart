import 'commerce_advanced_models.dart';

/// Typed customer and merchant order DTOs returned by SdkCommerce* controllers.
/// These models mirror the backend response contracts; they do not infer state.
class CustomerMerchantOrderBrief {
  final String id;
  final String storeId;
  final String storeName;
  final String status;
  final num discountAmount;
  final num totalAmount;
  final String currency;

  const CustomerMerchantOrderBrief({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.status,
    required this.discountAmount,
    required this.totalAmount,
    required this.currency,
  });

  factory CustomerMerchantOrderBrief.fromJson(CommerceJson json) =>
      CustomerMerchantOrderBrief(
        id: _str(json, 'id'),
        storeId: _str(json, 'storeId'),
        storeName: _str(json, 'storeName'),
        status: _str(json, 'status'),
        discountAmount: _num(json, 'discountAmount'),
        totalAmount: _num(json, 'totalAmount'),
        currency: _str(json, 'currency'),
      );
}

class CustomerCommerceOrder {
  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String fulfillmentStatus;
  final num discountAmount;
  final String? discountCode;
  final num totalAmount;
  final String currency;
  final DateTime? createdAt;
  final DateTime? customerConfirmedAt;
  final List<CustomerMerchantOrderBrief> merchantOrders;

  const CustomerCommerceOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.fulfillmentStatus,
    required this.discountAmount,
    this.discountCode,
    required this.totalAmount,
    required this.currency,
    this.createdAt,
    this.customerConfirmedAt,
    required this.merchantOrders,
  });

  factory CustomerCommerceOrder.fromJson(CommerceJson json) =>
      CustomerCommerceOrder(
        id: _str(json, 'id'),
        orderNumber: _str(json, 'orderNumber'),
        status: _str(json, 'status'),
        paymentStatus: _str(json, 'paymentStatus'),
        fulfillmentStatus: _str(json, 'fulfillmentStatus'),
        discountAmount: _num(json, 'discountAmount'),
        discountCode: _nullableStr(json, 'discountCode'),
        totalAmount: _num(json, 'totalAmount'),
        currency: _str(json, 'currency'),
        createdAt: _date(json, 'createdAt'),
        customerConfirmedAt: _date(json, 'customerConfirmedAt'),
        merchantOrders: _list(
          json,
          'merchantOrders',
        ).map(CustomerMerchantOrderBrief.fromJson).toList(growable: false),
      );
}

class ShipmentTracking {
  final String id;
  final String carrier;
  final String? trackingNumber;
  final String? trackingUrl;
  final String status;
  final DateTime? estimatedDeliveryAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final String? recipientName;
  final String? evidenceMediaAssetId;
  final String? signatureMediaAssetId;
  final DateTime? customerConfirmedAt;

  const ShipmentTracking({
    required this.id,
    required this.carrier,
    this.trackingNumber,
    this.trackingUrl,
    required this.status,
    this.estimatedDeliveryAt,
    this.shippedAt,
    this.deliveredAt,
    this.recipientName,
    this.evidenceMediaAssetId,
    this.signatureMediaAssetId,
    this.customerConfirmedAt,
  });

  factory ShipmentTracking.fromJson(CommerceJson json) => ShipmentTracking(
    id: _str(json, 'id'),
    carrier: _str(json, 'carrier'),
    trackingNumber: _nullableStr(json, 'trackingNumber'),
    trackingUrl: _nullableStr(json, 'trackingUrl'),
    status: _str(json, 'status'),
    estimatedDeliveryAt: _date(json, 'estimatedDeliveryAt'),
    shippedAt: _date(json, 'shippedAt'),
    deliveredAt: _date(json, 'deliveredAt'),
    recipientName: _nullableStr(json, 'recipientName'),
    evidenceMediaAssetId: _nullableStr(json, 'evidenceMediaAssetId'),
    signatureMediaAssetId: _nullableStr(json, 'signatureMediaAssetId'),
    customerConfirmedAt: _date(json, 'customerConfirmedAt'),
  );
}

class MerchantOrderTracking {
  final String id;
  final String storeId;
  final String storeName;
  final String status;
  final num subtotal;
  final num shippingAmount;
  final num discountAmount;
  final num totalAmount;
  final List<ShipmentTracking> shipments;

  const MerchantOrderTracking({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.status,
    required this.subtotal,
    required this.shippingAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.shipments,
  });

  factory MerchantOrderTracking.fromJson(CommerceJson json) =>
      MerchantOrderTracking(
        id: _str(json, 'id'),
        storeId: _str(json, 'storeId'),
        storeName: _str(json, 'storeName'),
        status: _str(json, 'status'),
        subtotal: _num(json, 'subtotal'),
        shippingAmount: _num(json, 'shippingAmount'),
        discountAmount: _num(json, 'discountAmount'),
        totalAmount: _num(json, 'totalAmount'),
        shipments: _list(
          json,
          'shipments',
        ).map(ShipmentTracking.fromJson).toList(growable: false),
      );
}

class OrderStatusEvent {
  final String id;
  final String entityType;
  final String fromStatus;
  final String toStatus;
  final String actorRole;
  final String? notes;
  final DateTime? createdAt;

  const OrderStatusEvent({
    required this.id,
    required this.entityType,
    required this.fromStatus,
    required this.toStatus,
    required this.actorRole,
    this.notes,
    this.createdAt,
  });

  factory OrderStatusEvent.fromJson(CommerceJson json) => OrderStatusEvent(
    id: _str(json, 'id'),
    entityType: _str(json, 'entityType'),
    fromStatus: _str(json, 'fromStatus'),
    toStatus: _str(json, 'toStatus'),
    actorRole: _str(json, 'actorRole'),
    notes: _nullableStr(json, 'notes'),
    createdAt: _date(json, 'createdAt'),
  );
}

class CommerceOrderTracking {
  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String fulfillmentStatus;
  final num subtotal;
  final num shippingAmount;
  final num discountAmount;
  final String? discountCode;
  final num totalAmount;
  final String currency;
  final DateTime? createdAt;
  final DateTime? customerConfirmedAt;
  final List<MerchantOrderTracking> merchantOrders;
  final List<OrderStatusEvent> history;

  const CommerceOrderTracking({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.fulfillmentStatus,
    required this.subtotal,
    required this.shippingAmount,
    required this.discountAmount,
    this.discountCode,
    required this.totalAmount,
    required this.currency,
    this.createdAt,
    this.customerConfirmedAt,
    required this.merchantOrders,
    required this.history,
  });

  factory CommerceOrderTracking.fromJson(CommerceJson json) =>
      CommerceOrderTracking(
        id: _str(json, 'id'),
        orderNumber: _str(json, 'orderNumber'),
        status: _str(json, 'status'),
        paymentStatus: _str(json, 'paymentStatus'),
        fulfillmentStatus: _str(json, 'fulfillmentStatus'),
        subtotal: _num(json, 'subtotal'),
        shippingAmount: _num(json, 'shippingAmount'),
        discountAmount: _num(json, 'discountAmount'),
        discountCode: _nullableStr(json, 'discountCode'),
        totalAmount: _num(json, 'totalAmount'),
        currency: _str(json, 'currency'),
        createdAt: _date(json, 'createdAt'),
        customerConfirmedAt: _date(json, 'customerConfirmedAt'),
        merchantOrders: _list(
          json,
          'merchantOrders',
        ).map(MerchantOrderTracking.fromJson).toList(growable: false),
        history: _list(
          json,
          'history',
        ).map(OrderStatusEvent.fromJson).toList(growable: false),
      );
}

class MerchantOrderSummary {
  final String id;
  final String orderId;
  final String orderNumber;
  final String storeId;
  final String storeName;
  final String status;
  final num subtotal;
  final num shippingAmount;
  final num discountAmount;
  final num totalAmount;
  final String currency;
  final String customerName;
  final String customerPhone;
  final String deliveryCity;
  final int itemCount;
  final DateTime? createdAt;

  const MerchantOrderSummary({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.storeId,
    required this.storeName,
    required this.status,
    required this.subtotal,
    required this.shippingAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.currency,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryCity,
    required this.itemCount,
    this.createdAt,
  });

  factory MerchantOrderSummary.fromJson(CommerceJson json) =>
      MerchantOrderSummary(
        id: _str(json, 'id'),
        orderId: _str(json, 'orderId'),
        orderNumber: _str(json, 'orderNumber'),
        storeId: _str(json, 'storeId'),
        storeName: _str(json, 'storeName'),
        status: _str(json, 'status'),
        subtotal: _num(json, 'subtotal'),
        shippingAmount: _num(json, 'shippingAmount'),
        discountAmount: _num(json, 'discountAmount'),
        totalAmount: _num(json, 'totalAmount'),
        currency: _str(json, 'currency'),
        customerName: _str(json, 'customerName'),
        customerPhone: _str(json, 'customerPhone'),
        deliveryCity: _str(json, 'deliveryCity'),
        itemCount: _num(json, 'itemCount').toInt(),
        createdAt: _date(json, 'createdAt'),
      );
}

class MerchantOrderLine {
  final String productId;
  final String productName;
  final String? sku;
  final int quantity;
  final num unitPrice;
  final num totalPrice;
  final String? variantName;
  final num discountAmount;

  const MerchantOrderLine({
    required this.productId,
    required this.productName,
    this.sku,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.variantName,
    required this.discountAmount,
  });

  factory MerchantOrderLine.fromJson(CommerceJson json) => MerchantOrderLine(
    productId: _str(json, 'productId'),
    productName: _str(json, 'productName'),
    sku: _nullableStr(json, 'sku'),
    quantity: _num(json, 'quantity').toInt(),
    unitPrice: _num(json, 'unitPrice'),
    totalPrice: _num(json, 'totalPrice'),
    variantName: _nullableStr(json, 'variantName'),
    discountAmount: _num(json, 'discountAmount'),
  );
}

class MerchantOrderDetails {
  final String id;
  final String orderId;
  final String orderNumber;
  final String storeId;
  final String storeName;
  final String status;
  final String currency;
  final num subtotal;
  final num shippingAmount;
  final num discountAmount;
  final num totalAmount;
  final String customerName;
  final String customerPhone;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? region;
  final String? postalCode;
  final String country;
  final String? customerNotes;
  final List<MerchantOrderLine> items;
  final List<ShipmentTracking> shipments;

  const MerchantOrderDetails({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.storeId,
    required this.storeName,
    required this.status,
    required this.currency,
    required this.subtotal,
    required this.shippingAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.customerName,
    required this.customerPhone,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.region,
    this.postalCode,
    required this.country,
    this.customerNotes,
    required this.items,
    required this.shipments,
  });

  factory MerchantOrderDetails.fromJson(CommerceJson json) =>
      MerchantOrderDetails(
        id: _str(json, 'id'),
        orderId: _str(json, 'orderId'),
        orderNumber: _str(json, 'orderNumber'),
        storeId: _str(json, 'storeId'),
        storeName: _str(json, 'storeName'),
        status: _str(json, 'status'),
        currency: _str(json, 'currency'),
        subtotal: _num(json, 'subtotal'),
        shippingAmount: _num(json, 'shippingAmount'),
        discountAmount: _num(json, 'discountAmount'),
        totalAmount: _num(json, 'totalAmount'),
        customerName: _str(json, 'customerName'),
        customerPhone: _str(json, 'customerPhone'),
        addressLine1: _str(json, 'addressLine1'),
        addressLine2: _nullableStr(json, 'addressLine2'),
        city: _str(json, 'city'),
        region: _nullableStr(json, 'region'),
        postalCode: _nullableStr(json, 'postalCode'),
        country: _str(json, 'country'),
        customerNotes: _nullableStr(json, 'customerNotes'),
        items: _list(
          json,
          'items',
        ).map(MerchantOrderLine.fromJson).toList(growable: false),
        shipments: _list(
          json,
          'shipments',
        ).map(ShipmentTracking.fromJson).toList(growable: false),
      );
}

class AssignedDeliveryTask {
  final String shipmentId;
  final String merchantOrderId;
  final String orderId;
  final String orderNumber;
  final String storeId;
  final String storeName;
  final String carrier;
  final String? trackingNumber;
  final String? trackingUrl;
  final String shipmentStatus;
  final DateTime? estimatedDeliveryAt;
  final num amountDue;
  final String currency;
  final String recipientName;
  final String recipientPhone;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? region;
  final String? postalCode;
  final String country;
  final List<MerchantOrderLine> items;

  const AssignedDeliveryTask({
    required this.shipmentId,
    required this.merchantOrderId,
    required this.orderId,
    required this.orderNumber,
    required this.storeId,
    required this.storeName,
    required this.carrier,
    this.trackingNumber,
    this.trackingUrl,
    required this.shipmentStatus,
    this.estimatedDeliveryAt,
    required this.amountDue,
    required this.currency,
    required this.recipientName,
    required this.recipientPhone,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.region,
    this.postalCode,
    required this.country,
    required this.items,
  });

  factory AssignedDeliveryTask.fromJson(CommerceJson json) =>
      AssignedDeliveryTask(
        shipmentId: _str(json, 'shipmentId'),
        merchantOrderId: _str(json, 'merchantOrderId'),
        orderId: _str(json, 'orderId'),
        orderNumber: _str(json, 'orderNumber'),
        storeId: _str(json, 'storeId'),
        storeName: _str(json, 'storeName'),
        carrier: _str(json, 'carrier'),
        trackingNumber: _nullableStr(json, 'trackingNumber'),
        trackingUrl: _nullableStr(json, 'trackingUrl'),
        shipmentStatus: _str(json, 'shipmentStatus'),
        estimatedDeliveryAt: _date(json, 'estimatedDeliveryAt'),
        amountDue: _num(json, 'amountDue'),
        currency: _str(json, 'currency'),
        recipientName: _str(json, 'recipientName'),
        recipientPhone: _str(json, 'recipientPhone'),
        addressLine1: _str(json, 'addressLine1'),
        addressLine2: _nullableStr(json, 'addressLine2'),
        city: _str(json, 'city'),
        region: _nullableStr(json, 'region'),
        postalCode: _nullableStr(json, 'postalCode'),
        country: _str(json, 'country'),
        items: _list(
          json,
          'items',
        ).map(MerchantOrderLine.fromJson).toList(growable: false),
      );
}

Object? _read(CommerceJson json, String key) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];

String _str(CommerceJson json, String key) =>
    _read(json, key)?.toString() ?? '';

String? _nullableStr(CommerceJson json, String key) {
  final value = _read(json, key)?.toString().trim();
  return value == null || value.isEmpty ? null : value;
}

num _num(CommerceJson json, String key) {
  final value = _read(json, key);
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _date(CommerceJson json, String key) =>
    DateTime.tryParse(_read(json, key)?.toString() ?? '');

List<CommerceJson> _list(CommerceJson json, String key) =>
    commerceJsonList(_read(json, key), label: key);
