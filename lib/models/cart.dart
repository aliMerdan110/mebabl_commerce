import 'cart_item.dart';

class Cart {
  final String id;
  final List<CartItem> items;
  final int totalPrice;
  final String currency;

  const Cart({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.currency,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    final items = json['items'] as List<dynamic>? ?? [];

    return Cart(
      id: json['id'] as String,
      items: items
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String,
    );
  }
}
