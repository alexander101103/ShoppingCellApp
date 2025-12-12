import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import '../controllers/theme_controller.dart';
import '../services/supabase_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController searchController = TextEditingController();
  final _supabaseService = SupabaseService();

  late AnimationController typingController;
  late Animation<double> searchIconScale;
  late Animation<double> glowAnimation;

  final List<String> bannerImages = [
    "https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=1600&q=80",
    "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1600&q=80",
  ];

  final List<String> categories = ["Samsung", "Xiaomi", "iPhone"];
  int selectedCategory = 0;

  List<Product> allProducts = [];
  List<Product> displayedProducts = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    searchIconScale = Tween<double>(
      begin: 1.0,
      end: 1.25,
    ).animate(CurvedAnimation(parent: typingController, curve: Curves.easeOut));

    glowAnimation = Tween<double>(
      begin: 0.0,
      end: 8.0,
    ).animate(CurvedAnimation(parent: typingController, curve: Curves.easeOut));

    searchController.addListener(() {
      if (searchController.text.isNotEmpty) {
        typingController.forward();
        _filterProducts();
      } else {
        typingController.reverse();
        _filterProductsByCategory();
      }
    });

    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final products = await _supabaseService.getAllProducts();

      setState(() {
        allProducts = products;
        _filterProductsByCategory();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal memuat produk: ${e.toString()}';
        isLoading = false;
      });
      print('Error fetching products: $e');
    }
  }

  void _filterProductsByCategory() {
    setState(() {
      displayedProducts = allProducts
          .where((p) => p.category == categories[selectedCategory])
          .toList();
    });
  }

  void _filterProducts() {
    final query = searchController.text.toLowerCase();
    setState(() {
      displayedProducts = allProducts
          .where(
            (p) =>
                p.category == categories[selectedCategory] &&
                p.name.toLowerCase().contains(query),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    typingController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeController = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        titleSpacing: 16,
        title: Text(
          "Shopping Cell",
          style: TextStyle(
            fontFamily: "NotoSans",
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: themeController.toggleTheme,
              child: Text(
                themeController.isDarkMode ? "🌙" : "☀️",
                style: const TextStyle(
                  fontSize: 28,
                  fontFamily: "NotoColorEmoji",
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchProducts,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CarouselSlider(
                    items: bannerImages.map((url) {
                      return Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      );
                    }).toList(),
                    options: CarouselOptions(
                      height: 185,
                      autoPlay: true,
                      autoPlayCurve: Curves.easeOut,
                      viewportFraction: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AnimatedBuilder(
                  animation: typingController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: glowAnimation.value > 0
                            ? [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: glowAnimation.value,
                                  offset: const Offset(0, 0),
                                ),
                              ]
                            : [],
                      ),
                      child: Row(
                        children: [
                          ScaleTransition(
                            scale: searchIconScale,
                            child: const Text(
                              "🔍",
                              style: TextStyle(
                                fontSize: 24,
                                fontFamily: "NotoColorEmoji",
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              style: const TextStyle(fontFamily: "NotoSans"),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Cari HP terbaru…",
                                hintStyle: TextStyle(
                                  fontFamily: "NotoSans",
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: searchController.text.isNotEmpty
                                ? GestureDetector(
                                    key: const ValueKey("clear"),
                                    onTap: () {
                                      searchController.clear();
                                      typingController.reverse();
                                    },
                                    child: const Text(
                                      "❌",
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontFamily: "NotoColorEmoji",
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(key: ValueKey("empty")),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 46,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, index) {
                    final bool isSelected = selectedCategory == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() => selectedCategory = index);
                        _filterProductsByCategory();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.brightness == Brightness.dark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          categories[index],
                          style: TextStyle(
                            fontFamily: "NotoSans",
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildProductsGrid(theme),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsGrid(ThemeData theme) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "NotoSans",
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchProducts,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (displayedProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            children: [
              const Text(
                "📱",
                style: TextStyle(fontSize: 64, fontFamily: "NotoColorEmoji"),
              ),
              const SizedBox(height: 16),
              Text(
                searchController.text.isNotEmpty
                    ? 'Tidak ada produk yang cocok dengan pencarian'
                    : 'Belum ada produk ${categories[selectedCategory]}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "NotoSans",
                  fontSize: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      itemCount: displayedProducts.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.74,
      ),
      itemBuilder: (_, index) {
        final product = displayedProducts[index];
        return ProductCard(
          product: product,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
