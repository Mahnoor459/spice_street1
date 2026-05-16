import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spice_street/screens/checkout_screen.dart';
import 'package:spice_street/providers/food_provider.dart';
import 'package:spice_street/models/food_item.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final foodProvider = Provider.of<FoodProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: foodProvider.cart.isEmpty
          ? const Center(
              child: Text(
                "Your cart is empty!",
                style: TextStyle(fontSize: 18),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: foodProvider.cart.length,
                    itemBuilder: (context, index) {
                      final cartItem = foodProvider.cart[index];
                      // Cast back to your strong FoodItem type safely
                      final FoodItem food = cartItem['product'] as FoodItem;
                      final int quantity = cartItem['quantity'] ?? 1;

                      return ListTile(
                        leading: food.image.isNotEmpty
                            ? Image.network(
                                food.image,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.orange),
                              )
                            : const Icon(Icons.fastfood, color: Colors.orange),
                        title: Text(food.name),
                        subtitle: Text("Rs. ${food.price} x $quantity"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            foodProvider.removeFromCart(index);
                          },
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Amount:",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Rs. ${foodProvider.totalAmount}", // Uses your built-in getter calculations
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutScreen(
                                  cartItems: foodProvider.cart,
                                  totalAmount: foodProvider.totalAmount,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Proceed to Checkout",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}