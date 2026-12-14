class OrderModel {
  final int? id;
  final int userId;
  final double total;
  final String status;
  final int estimatedTime;
  final String orderDate;

  OrderModel({
    this.id,
    required this.userId,
    required this.total,
    required this.status,
    this.estimatedTime = 15,
    required this.orderDate,
  });

  static double _parseDouble(dynamic value, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int?,
      userId: _parseInt(map['user_id'] ?? map['userId']),
      total: _parseDouble(map['total']),
      status: (map['status'] ?? 'Preparing').toString(),
      estimatedTime: _parseInt(
        map['estimated_time'] ?? map['estimatedTime'],
        fallback: 15,
      ),
      orderDate: (map['order_date'] ?? map['orderDate'] ?? '').toString(),
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      OrderModel.fromMap(json);
}