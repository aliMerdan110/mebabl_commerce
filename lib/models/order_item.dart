class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final String? variantId;
  final num unitPrice;
  final int quantity;
  final num totalPrice;

  const OrderItem({
    this.id = '',
    required this.productId,
    required this.productName,
    this.variantId,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Product',
      variantId: json['variantId']?.toString(),
      unitPrice: _number(json['unitPrice']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      totalPrice: _number(json['totalPrice']),
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;
}
