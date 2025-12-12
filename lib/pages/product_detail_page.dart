import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _supabaseService = SupabaseService();

  bool isAddingToCart = false;
  int qty = 1;

  Future<void> _addToCart() async {
    if (!_supabaseService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Silakan login terlebih dahulu")),
      );
      return;
    }

    setState(() => isAddingToCart = true);

    try {
      await _supabaseService.addToCart(
        productId: widget.product.id,
        quantity: qty,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🛒 ${widget.product.name} ditambahkan ($qty)"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Gagal: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isAddingToCart = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              "⬅️",
              style: TextStyle(fontFamily: "NotoColorEmoji", fontSize: 28),
            ),
          ),
        ),
        title: const Text(
          "Detail Produk",
          style: TextStyle(fontFamily: "NotoSans"),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 350,
              width: double.infinity,
              color: Colors.grey.shade200,
              child: Image.network(widget.product.imageUrl, fit: BoxFit.cover),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.product.category,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontFamily: "NotoSans",
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    widget.product.name,
                    style: TextStyle(
                      fontFamily: "NotoSans",
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    widget.product.formattedPrice,
                    style: TextStyle(
                      fontFamily: "NotoSans",
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        "Stok: ${widget.product.stock}",
                        style: TextStyle(
                          fontFamily: "NotoSans",
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    "Deskripsi",
                    style: TextStyle(
                      fontFamily: "NotoSans",
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: TextStyle(
                      fontFamily: "NotoSans",
                      height: 1.5,
                      fontSize: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),

                  if (widget.product.specifications != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      "Spesifikasi",
                      style: TextStyle(
                        fontFamily: "NotoSans",
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.product.specifications!,
                      style: TextStyle(
                        fontFamily: "NotoSans",
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (qty > 1) setState(() => qty--);
                },
                child: const Text(
                  "➖",
                  style: TextStyle(fontFamily: "NotoColorEmoji", fontSize: 28),
                ),
              ),
              const SizedBox(width: 16),

              Text(
                qty.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: "NotoSans",
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(width: 16),

              GestureDetector(
                onTap: () => setState(() => qty++),
                child: const Text(
                  "➕",
                  style: TextStyle(fontFamily: "NotoColorEmoji", fontSize: 28),
                ),
              ),
              const Spacer(),

              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: widget.product.stock == 0 || isAddingToCart
                      ? null
                      : _addToCart,

                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),

                  child: isAddingToCart
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          "🛒 Tambah",
                          style: TextStyle(
                            fontFamily: "NotoSans",
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
