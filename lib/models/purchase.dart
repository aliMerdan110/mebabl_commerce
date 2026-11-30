class Purchase {
  final String id;
  final String orderId;
  final num amount;
  final String currency;
  final String status;
  final DateTime createdAt;

  const Purchase({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      amount: _number(json['amount']),
      currency: json['currency']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Unknown',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  static num _number(Object? value) => value is num
      ? value
      : num.tryParse(value?.toString() ?? '') ?? 0;
}
