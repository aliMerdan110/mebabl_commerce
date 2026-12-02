class CartItem {
  final String id;
  final String productId;
  final String productName;
  final String? variantId;
  final String? variantName;
  final num unitPrice;
  final int quantity;
  final num totalPrice;
  final String currency;

  const CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    this.variantId,
    this.variantName,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    this.currency = '',
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: (json['id'] ?? json['cartItemId'])?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Product',
      variantId: (json['variantId'] ?? json['productVariantId'])?.toString(),
      variantName: json['variantName']?.toString(),
      unitPrice: _number(json['unitPrice']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      totalPrice: _number(json['totalPrice']),
      currency: json['currency']?.toString() ?? '',
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;
}
