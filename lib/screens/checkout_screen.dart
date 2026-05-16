import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:spice_street/providers/food_provider.dart';
import 'package:spice_street/models/food_item.dart';
import 'package:spice_street/screens/order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double totalAmount;

  const CheckoutScreen({required this.cartItems, required this.totalAmount});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;

  void _placeOrder() async {
    setState(() => _isLoading = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Order Error: Please enable location context permissions.")),
          );
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
        String customerName = userDoc.exists ? (userDoc['name'] ?? 'Guest Customer') : 'Guest Customer';
        String customerPhone = userDoc.exists ? (userDoc['phone'] ?? 'No Phone') : 'No Phone';

        // Flatten our structured FoodItem classes into primitive collections for Firestore conversion compatibility
        List<Map<String, dynamic>> flatFirebaseItems = [];
        for (var item in widget.cartItems) {
          final FoodItem food = item['product'] as FoodItem;
          final int qty = item['quantity'] ?? 1;
          
          flatFirebaseItems.add({
            'id': food.id,
            'name': food.name,
            'price': food.price,
            'image': food.image,
            'quantity': qty,
          });
        }

        final orderId = FirebaseFirestore.instance.collection('orders').doc().id;
        
        await FirebaseFirestore.instance.collection('orders').doc(orderId).set({
          'orderId': orderId,
          'customerId': currentUser.uid,
          'customerName': customerName,
          'customerPhone': customerPhone,
          'customerEmail': currentUser.email,
          'items': flatFirebaseItems,
          'totalAmount': widget.totalAmount,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'status': 'Pending',
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Wipes local state cache cleanly after order is successfully processed
        Provider.of<FoodProvider>(context, listen: false).clearCart();

        setState(() => _isLoading = false);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => OrderConfirmationScreen(orderId: orderId)),
          (route) => false,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to place order: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirm Checkout"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Order Summary",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        final FoodItem food = item['product'] as FoodItem;
                        final int qty = item['quantity'] ?? 1;

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          child: ListTile(
                            leading: food.image.isNotEmpty
                                ? Image.network(
                                    food.image,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.orange),
                                  )
                                : const Icon(Icons.fastfood, color: Colors.orange),
                            title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("Rs. ${food.price} x $qty"),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(thickness: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Payable:",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Rs. ${widget.totalAmount}",
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ],
                    ),
                    key: const Key('checkout_payable_row'),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text(
                        "Authorize & Place Order",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}