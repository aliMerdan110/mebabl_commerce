class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final String? variantId;
  final String? variantName;
  final String? sku;
  final num unitPrice;
  final int quantity;
  final num totalPrice;
  final num discountAmount;

  const OrderItem({
    this.id = '',
    required this.productId,
    required this.productName,
    this.variantId,
    this.variantName,
    this.sku,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    this.discountAmount = 0,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Product',
      variantId: (json['variantId'] ?? json['productVariantId'])?.toString(),
      variantName: json['variantName']?.toString(),
      sku: json['sku']?.toString(),
      unitPrice: _number(json['unitPrice']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      totalPrice: _number(json['totalPrice']),
      discountAmount: _number(json['discountAmount']),
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;
}
