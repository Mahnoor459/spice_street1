import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Run 'flutter pub add intl' if you want formatted dates, or use plain string formatting
import 'track_order_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Order History"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in to view your orders."))
          : StreamBuilder<QuerySnapshot>(
              // Filters the database to only show documents matching THIS logged-in user
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('customerId', isEqualTo: currentUser.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error loading orders: ${snapshot.error}"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "You haven't placed any orders yet!",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var orderDoc = snapshot.data!.docs[index];
                    var orderData = orderDoc.data() as Map<String, dynamic>;

                    String orderId = orderDoc.id;
                    double totalAmount = (orderData['totalAmount'] ?? 0.0).toDouble();
                    String status = orderData['status'] ?? 'Pending';
                    List<dynamic> items = orderData['items'] ?? [];

                    // Safely handle timestamp formatting
                    String formattedDate = "Recent Order";
                    if (orderData['createdAt'] != null) {
                      DateTime dateTime = (orderData['createdAt'] as Timestamp).toDate();
                      formattedDate = "${dateTime.day}/${dateTime.month}/${dateTime.year} - ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row: Date & Status Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formattedDate,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: status == 'Pending' ? Colors.red[50] : Colors.green[50],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: status == 'Pending' ? Colors.red : Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),

                            // Display summary text of items purchased
                            Text(
                              "Items: ${items.map((i) => "${i['name']} (x${i['quantity']})").join(', ')}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, color: Colors.black87),
                            ),
                            const SizedBox(height: 12),

                            // Footer Row: Total Price & Live Tracking Action Button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Rs. $totalAmount",
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    // Navigates directly into your freshly fixed open-source tracking screen
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TrackOrderScreen(orderId: orderId),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.map, size: 18),
                                  label: const Text("Track Order"),
                                  style: TextButton.styleFrom(foregroundColor: Colors.orange),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}