import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/menu_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<MenuItemModel> menuItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMenu();
  }

  Future<void> loadMenu() async {
    try {
      final data = await ApiService.fetchMenu();
      if (!mounted) return;
      setState(() {
        menuItems = data.map((e) => MenuItemModel.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading menu: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Menu")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadMenu,
              child: ListView.builder(
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  final available = item.isAvailable && item.stock > 0;

                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: ListTile(
                      leading: const Icon(Icons.fastfood),
                      title: Text(item.name),
                      subtitle: Text(
                        available
                            ? "RM ${item.price.toStringAsFixed(2)} • Stock: ${item.stock}"
                            : "RM ${item.price.toStringAsFixed(2)} • Sold Out",
                      ),
                      trailing: ElevatedButton(
                        onPressed: available
                            ? () {
                                context.read<CartProvider>().addItem(item);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${item.name} added to cart"),
                                  ),
                                );
                              }
                            : null,
                        child: Text(available ? "Add" : "Sold Out"),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}