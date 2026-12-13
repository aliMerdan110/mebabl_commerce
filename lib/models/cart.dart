import 'cart_item.dart';

class Cart {
  final String id;
  final List<CartItem> items;
  final num totalPrice;
  final String currency;

  const Cart({
    required this.id,
    required this.items,
    required this.totalPrice,
    this.currency = '',
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map(
          (item) => CartItem.fromJson(
            item.map((key, value) => MapEntry(key.toString(), value)),
          ),
        )
        .toList(growable: false);

    return Cart(
      id: (json['id'] ?? json['cartId'])?.toString() ?? '',
      items: items,
      totalPrice: _number(json['totalAmount'] ?? json['totalPrice']),
      currency:
          json['currency']?.toString() ??
          (items.isNotEmpty ? items.first.currency : ''),
    );
  }

  static num _number(Object? value) =>
      value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
}
