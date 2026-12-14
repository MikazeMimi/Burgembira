// lib/providers/cart_provider.dart
import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  bool isSubmitting = false;
  String? errorMessage;

  List<CartItemModel> get items => _items;

  void addItem(MenuItemModel item) {
    if (!item.isAvailable || item.stock <= 0) {
      errorMessage = '${item.name} is currently unavailable';
      notifyListeners();
      return;
    }

    int index = _items.indexWhere(
      (element) => element.menuItem.id == item.id,
    );
    if (index >= 0) {
      if (_items[index].quantity < item.stock) {
        _items[index].quantity++;
      } else {
        errorMessage = 'Maximum available stock (${item.stock}) reached';
      }
    } else {
      _items.add(CartItemModel(menuItem: item));
    }
    notifyListeners();
  }

  void removeItem(MenuItemModel item) {
    _items.removeWhere((element) => element.menuItem.id == item.id);
    notifyListeners();
  }

  void increaseQuantity(int index) {
    final maxStock = _items[index].menuItem.stock;
    if (maxStock > 0 && _items[index].quantity >= maxStock) {
      errorMessage = 'Maximum available stock ($maxStock) reached';
      notifyListeners();
      return;
    }
    _items[index].quantity++;
    notifyListeners();
  }

  void decreaseQuantity(int index) {
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  double get total {
    double sum = 0;
    for (var item in _items) {
      sum += item.subtotal;
    }
    return sum;
  }

  void clearCart() {
    _items.clear();
    errorMessage = null;
    notifyListeners();
  }

  Future<JsonMap?> checkout({
    required int userId,
    int estimatedTime = 15,
  }) async {
    if (_items.isEmpty) {
      errorMessage = 'Your cart is empty';
      notifyListeners();
      return null;
    }

    final payloadItems = [];
    for (final cartItem in _items) {
      final menuId = cartItem.menuItem.id;
      if (menuId == null) continue;
      payloadItems.add({
        'menu_id': menuId,
        'quantity': cartItem.quantity,
      });
    }

    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      final createdOrder = await ApiService.createOrder(
        userId: userId,
        items: payloadItems,
        estimatedTime: estimatedTime,
      );
      _items.clear();
      isSubmitting = false;
      notifyListeners();
      return createdOrder;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      isSubmitting = false;
      notifyListeners();
      return null;
    }
  }
}