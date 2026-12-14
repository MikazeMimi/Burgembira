import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/api_service.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  List<OrderModel> historyOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final data = await ApiService.fetchOrders(status: 'Completed');
      if (!mounted) return;
      setState(() {
        historyOrders = data.map((e) => OrderModel.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order History")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : historyOrders.isEmpty
              ? const Center(child: Text("No Completed Orders"))
              : RefreshIndicator(
                  onRefresh: loadHistory,
                  child: ListView.builder(
                    itemCount: historyOrders.length,
                    itemBuilder: (context, index) {
                      final order = historyOrders[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          leading: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text("Order #${order.id}"),
                          subtitle:
                              Text("RM ${order.total.toStringAsFixed(2)}"),
                          trailing: const Text(
                            "Completed",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}