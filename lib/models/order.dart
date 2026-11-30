import 'order_item.dart';

class Order {
  final String id;
  final List<OrderItem> items;
  final num totalPrice;
  final String currency;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Order({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return Order(
      id: (json['id'] ?? json['orderId'])?.toString() ?? '',
      items: rawItems
          .whereType<Map>()
          .map((item) => OrderItem.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .toList(growable: false),
      totalPrice: _number(json['totalAmount'] ?? json['totalPrice']),
      currency: json['currency']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Unknown',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;
}
