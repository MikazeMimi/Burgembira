// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<JsonMap> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw Exception(_tryDecodeError(res.body) ?? 'Invalid email or password (${res.statusCode})');
    }
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(_tryDecodeError(res.body) ?? 'Registration failed (${res.statusCode})');
    }
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<List<JsonMap>> fetchCustomers() async {
    final res = await http.get(Uri.parse('$baseUrl/users?role=customer'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load customers (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body);
    return data.cast<JsonMap>();
  }

  static Future<List<JsonMap>> fetchMenu() async {
    final res = await http.get(Uri.parse('$baseUrl/menu'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load menu (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body);
    return data.cast<JsonMap>();
  }

  static Future<JsonMap> toggleAvailability({
    required int menuId,
    required bool isAvailable,
    int? stock,
  }) async {
    final body = <String, dynamic>{'is_available': isAvailable};
    if (stock != null) body['stock'] = stock;

    final res = await http.patch(
      Uri.parse('$baseUrl/menu/$menuId/availability'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update availability: ${res.body}');
    }
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> createOrder({
    required int userId,
    required List items,
    int estimatedTime = 15,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'estimated_time': estimatedTime,
        'items': items,
      }),
    );
    if (res.statusCode == 201) {
      return jsonDecode(res.body) as JsonMap;
    }
    if (res.statusCode == 409) {
      throw Exception(_tryDecodeError(res.body) ?? 'Item is sold out or has insufficient stock');
    }
    throw Exception('Order failed (${res.statusCode}): ${res.body}');
  }

  static Future<List<JsonMap>> fetchOrders({
    String? status,
    int? userId,
  }) async {
    final query = <String, String>{};
    if (status != null) query['status'] = status;
    if (userId != null) query['user_id'] = userId.toString();

    final uri = Uri.parse('$baseUrl/orders').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load orders (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body);
    return data.cast<JsonMap>();
  }

  static Future<JsonMap> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update status: ${res.body}');
    }
    return jsonDecode(res.body) as JsonMap;
  }

  static String? _tryDecodeError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is JsonMap && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } catch (_) {}
    return null;
  }
}