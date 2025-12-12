import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {"full_name": fullName},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _client
          .from('products')
          .select()
          .order('created_at', ascending: false);

      return (response as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      print("Error fetching all products: $e");
      return [];
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await _client
          .from('products')
          .select()
          .eq('category', category)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching products category: $e');
      return [];
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _client
          .from('products')
          .select()
          .ilike('name', '%$query%')
          .order('created_at', ascending: false);

      return (response as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      print("Error searching products: $e");
      return [];
    }
  }

  Future<Product?> getProduct(int id) async {
    try {
      final data = await _client
          .from("products")
          .select()
          .eq("id", id)
          .single();

      return Product.fromJson(data);
    } catch (e) {
      print("Error get product: $e");
      return null;
    }
  }

  Future<List<CartItem>> getCart() async {
    if (!isLoggedIn) return [];

    try {
      final response = await _client
          .from('cart_items')
          .select('*, products(*)')
          .eq('user_id', currentUser!.id)
          .order('created_at', ascending: false);

      return (response as List).map((json) => CartItem.fromJson(json)).toList();
    } catch (e) {
      print("Error getting cart: $e");
      return [];
    }
  }

  Future<CartItem?> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    if (!isLoggedIn) throw Exception("User must login");

    try {
      final existing = await _client
          .from("cart_items")
          .select()
          .eq("user_id", currentUser!.id)
          .eq("product_id", productId)
          .maybeSingle();

      if (existing != null) {
        final updated = await _client
            .from("cart_items")
            .update({'quantity': existing['quantity'] + quantity})
            .eq("id", existing['id'])
            .select("*, products(*)")
            .single();

        return CartItem.fromJson(updated);
      }

      final inserted = await _client
          .from("cart_items")
          .insert({
            "user_id": currentUser!.id,
            "product_id": productId,
            "quantity": quantity,
          })
          .select("*, products(*)")
          .single();

      return CartItem.fromJson(inserted);
    } catch (e) {
      print("Error add to cart: $e");
      return null;
    }
  }

  Future<void> updateCartItemQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeFromCart(cartItemId);
      return;
    }

    try {
      await _client
          .from("cart_items")
          .update({"quantity": quantity})
          .eq("id", cartItemId);
    } catch (e) {
      print("Error updating cart qty: $e");
    }
  }

  Future<void> removeFromCart(int cartItemId) async {
    try {
      await _client.from("cart_items").delete().eq("id", cartItemId);
    } catch (e) {
      print("Error delete cart: $e");
    }
  }

  Future<void> clearCart() async {
    if (!isLoggedIn) return;

    try {
      await _client.from("cart_items").delete().eq("user_id", currentUser!.id);
    } catch (e) {
      print("Error clear cart: $e");
    }
  }

  Future<UserProfile?> getUserProfile() async {
    if (!isLoggedIn) return null;

    try {
      final data = await _client
          .from("profiles")
          .select()
          .eq("id", currentUser!.id)
          .maybeSingle();

      if (data == null) return null;

      return UserProfile.fromJson(data);
    } catch (e) {
      print("Error loading profile: $e");
      return null;
    }
  }

  Future<void> updateUserProfile({
    String? fullName,
    String? phoneNumber,
    String? address,
  }) async {
    if (!isLoggedIn) throw Exception("User must login");

    try {
      await _client
          .from("profiles")
          .update({
            "full_name": fullName,
            "phone_number": phoneNumber,
            "address": address,
          })
          .eq("id", currentUser!.id);
    } catch (e) {
      print("Error update profile: $e");
      rethrow;
    }
  }
}
