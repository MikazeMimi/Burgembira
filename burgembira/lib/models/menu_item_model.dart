class MenuItemModel {
  final int? id;
  final String name;
  final double price;
  final String category;
  final int stock;
  final bool isAvailable;

  MenuItemModel({
    this.id,
    required this.name,
    required this.price,
    required this.category,
    this.stock = 20,
    this.isAvailable = true,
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

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    final stockVal = _parseInt(map['stock'], fallback: 20);
    return MenuItemModel(
      id: map['id'] as int?,
      name: (map['name'] ?? '').toString(),
      price: _parseDouble(map['price']),
      category: (map['category'] ?? '').toString(),
      stock: stockVal,
      isAvailable: map['is_available'] is bool
          ? map['is_available'] as bool
          : stockVal > 0,
    );
  }

  factory MenuItemModel.fromJson(Map<String, dynamic> json) =>
      MenuItemModel.fromMap(json);
}