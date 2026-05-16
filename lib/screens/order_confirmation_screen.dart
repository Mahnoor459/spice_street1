import 'package:flutter/material.dart';
import 'package:spice_street/screens/track_order_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final String orderId;
  
  const OrderConfirmationScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDFB), // Soft clean off-white background
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Visual Checkmark Icon
              const Icon(Icons.check_circle, size: 100, color: Colors.green),
              const SizedBox(height: 24),
              
              // Status Header
              const Text(
                "Order Placed Successfully!", 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Firebase Order Tracking Reference String
              Text(
                "Order ID: $orderId", 
                style: const TextStyle(color: Colors.grey, fontSize: 15),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              // 1. PRIMARY ACTION: Track Delivery Map
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => TrackOrderScreen(orderId: orderId)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF3E0), // Soft cream orange from your screenshot
                  foregroundColor: Colors.orange,
                  elevation: 0, // Flat premium design language match
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text(
                  "Track Delivery Map", 
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              
              // 2. SECONDARY ACTION: Safe Reset Back To Home Marketplace Gateway
              TextButton.icon(
                onPressed: () {
                  // Clears history stack completely so cart state resets cleanly
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                },
                icon: const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 20),
                label: const Text(
                  "Go Back to Home",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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