import 'order_item.dart';

class Order {
  final String id;
  final List<OrderItem> items;
  final int totalPrice;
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
    final items = json['items'] as List<dynamic>? ?? [];

    return Order(
      id: json['id'] as String,
      items: items
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );
  }
}
