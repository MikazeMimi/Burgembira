import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool isLoading = false;
  String? errorMessage;

  List<OrderModel> get orders => _orders;

  List<OrderModel> get activeOrders =>
      _orders.where((o) => o.status != 'Completed').toList();

  List<OrderModel> get completedOrders =>
      _orders.where((o) => o.status == 'Completed').toList();

  Future<void> fetchOrders({int? userId}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final rawList = await ApiService.fetchOrders(userId: userId);
      _orders = rawList.map((e) => OrderModel.fromJson(e)).toList();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status) async {
    errorMessage = null;
    try {
      final updated = await ApiService.updateOrderStatus(
        orderId: orderId,
        status: status,
      );
      final updatedModel = OrderModel.fromJson(updated);
      final idx = _orders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        _orders[idx] = updatedModel;
      }
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}