import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/product.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final SupabaseService _supabase = SupabaseService();
  bool isLoading = true;
  List<CartItem> cart = [];

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    setState(() => isLoading = true);

    final items = await _supabase.getCart();
    setState(() {
      cart = items;
      isLoading = false;
    });
  }

  Future<void> increaseQty(CartItem item) async {
    await _supabase.updateCartItemQuantity(
      cartItemId: item.id,
      quantity: item.quantity + 1,
    );
    loadCart();
  }

  Future<void> decreaseQty(CartItem item) async {
    if (item.quantity == 1) {
      await _supabase.removeFromCart(item.id);
    } else {
      await _supabase.updateCartItemQuantity(
        cartItemId: item.id,
        quantity: item.quantity - 1,
      );
    }
    loadCart();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Keranjang",
          style: TextStyle(fontFamily: "NotoSans"),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : cart.isEmpty
          ? const Center(
              child: Text(
                "Keranjang masih kosong 🛒",
                style: TextStyle(fontSize: 16, fontFamily: "NotoSans"),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cart.length,
              itemBuilder: (_, i) {
                final item = cart[i];
                final product = item.product;

                if (product == null) return Container();

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: theme.colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),
                        child: Image.network(
                          product.imageUrl,
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),

                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontFamily: "NotoSans",
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                              const SizedBox(height: 6),

                              Text(
                                product.formattedPrice,
                                style: TextStyle(
                                  fontFamily: "NotoSans",
                                  color: theme.colorScheme.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => decreaseQty(item),
                                    child: const Text(
                                      "➖",
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontFamily: "NotoColorEmoji",
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  Text(
                                    item.quantity.toString(),
                                    style: const TextStyle(
                                      fontFamily: "NotoSans",
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  GestureDetector(
                                    onTap: () => increaseQty(item),
                                    child: const Text(
                                      "➕",
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontFamily: "NotoColorEmoji",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
