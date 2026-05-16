import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';

class FoodProvider with ChangeNotifier {
  List<FoodItem> _items = [];
  List<FoodItem> _bestSellingItems = []; // Hold your best sellers
  List<Map<String, dynamic>> _cart = [];
  bool _isLoading = false;

  List<FoodItem> get items => _items;
  List<FoodItem> get bestSellingItems => _bestSellingItems; // Getter for UI exposure
  List<Map<String, dynamic>> get cart => _cart;
  bool get isLoading => _isLoading;

  // 1. Fetches All Standard Products
  Future<void> getFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();

      print("Total docs: ${snapshot.docs.length}");
      _items = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        print("Checking doc: $data");

        try {
          final item = FoodItem(
            id: doc.id,
            name: data['name'] ?? 'No Name',
            price: double.tryParse(data['price'].toString()) ?? 0.0,
            description: data['description'] ?? '',
            category: data['category'] ?? '',
            image: data['image'] ?? '',
          );
          _items.add(item);
        } catch (e) {
          print("ERROR IN DOC: $data");
          print("ERROR: $e");
        }
      }
    } catch (e) {
      print("Firebase Fetch Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. NEW: Fetches Best Selling Products from a specific category
  Future<void> fetchBestSelling() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('category', isEqualTo: 'Best Selling') // Must match your console value exactly
          .get();

      _bestSellingItems = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        try {
          final item = FoodItem(
            id: doc.id,
            name: data['name'] ?? 'No Name',
            price: double.tryParse(data['price'].toString()) ?? 0.0,
            description: data['description'] ?? '',
            category: data['category'] ?? '',
            image: data['image'] ?? '',
          );
          _bestSellingItems.add(item);
        } catch (e) {
          print("ERROR IN BEST SELLING DOC: $e");
        }
      }
    } catch (e) {
      print("Firebase Best Selling Fetch Error: $e");
    }
    notifyListeners();
  }

  // 3. Local Cart Management Operations
  void addToCartLocal(FoodItem food, int qty) {
    _cart.add({
      "product": food,
      "quantity": qty,
    });
    notifyListeners();
  }

  double get totalAmount {
    double total = 0.0;
    for (var item in _cart) {
      total += (item['product'] as FoodItem).price * item['quantity'];
    }
    return total;
  }

  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  // 4. NEW: Clear Cart after an absolute checkout order placement conversion
  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}