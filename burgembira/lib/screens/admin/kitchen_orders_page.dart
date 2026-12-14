import 'package:flutter/material.dart';
import '../../models/menu_item_model.dart';
import '../../models/order_model.dart';
import '../../services/api_service.dart';

class KitchenOrdersPage extends StatefulWidget {
  const KitchenOrdersPage({super.key});

  @override
  State<KitchenOrdersPage> createState() => _KitchenOrdersPageState();
}

class _KitchenOrdersPageState extends State<KitchenOrdersPage> {
  List<OrderModel> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final data = await ApiService.fetchOrders();
      if (!mounted) return;
      setState(() {
        orders = data
            .map((e) => OrderModel.fromJson(e))
            .where((o) => o.status != 'Completed')
            .toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> updateOrder(int orderId, String status) async {
    await ApiService.updateOrderStatus(orderId: orderId, status: status);
    await loadOrders();
  }

  Future<void> openMenuAvailabilityDialog() async {
    final rawMenu = await ApiService.fetchMenu();
    final items = rawMenu.map((e) => MenuItemModel.fromJson(e)).toList();
    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return SwitchListTile(
                  title: Text(item.name),
                  subtitle: Text("Stock: ${item.stock}"),
                  value: item.isAvailable,
                  onChanged: (val) async {
                    final updated = await ApiService.toggleAvailability(
                      menuId: item.id!,
                      isAvailable: val,
                      stock: val && item.stock == 0 ? 10 : null,
                    );
                    setModalState(() {
                      items[index] = MenuItemModel.fromJson(updated);
                    });
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kitchen Orders"),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2),
            tooltip: "Menu Availability",
            onPressed: openMenuAvailabilityDialog,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadOrders,
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order #${order.id}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text("RM ${order.total.toStringAsFixed(2)}"),
                          Text(order.status),
                          const SizedBox(height: 10),
                          if (order.status == 'Preparing')
                            ElevatedButton(
                              onPressed: () => updateOrder(
                                order.id!,
                                'Ready To Pick Up',
                              ),
                              child: const Text("Ready To Pick Up"),
                            ),
                          if (order.status == 'Ready To Pick Up')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () => updateOrder(
                                order.id!,
                                'Completed',
                              ),
                              child: const Text("Complete Order"),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}