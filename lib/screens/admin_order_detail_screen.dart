import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class AdminOrderDetailScreen extends StatelessWidget {
  final DocumentSnapshot orderSnapshot;

  const AdminOrderDetailScreen({Key? key, required this.orderSnapshot}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var orderData = orderSnapshot.data() as Map<String, dynamic>;
    
    // Customer profile info extraction
    String customerName = orderData['customerName'] ?? 'Guest User';
    String phone = orderData['customerPhone'] ?? 'No Phone';
    String email = orderData['customerEmail'] ?? 'No Email';
    String currentStatus = orderData['status'] ?? 'Pending';
    double totalAmount = (orderData['totalAmount'] ?? 0.0).toDouble();
    
    // Ordered items list extraction
    List<dynamic> items = orderData['items'] ?? [];

    // Map Coordinates safe parsing
    double lat = 0.0;
    double lng = 0.0;
    if (orderData['latitude'] != null && orderData['longitude'] != null) {
      lat = (orderData['latitude'] is String) ? double.parse(orderData['latitude']) : orderData['latitude'].toDouble();
      lng = (orderData['longitude'] is String) ? double.parse(orderData['longitude']) : orderData['longitude'].toDouble();
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Order Deep-Dive View"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // TOP LAYER: Customer Details & Ordered Items Breakdown
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Customer Info Card
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("CUSTOMER PROFILE", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 13)),
                          const Divider(height: 15),
                          Row(
                            children: [
                              const Icon(Icons.person, color: Colors.grey, size: 20),
                              const SizedBox(width: 10),
                              Text(customerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone, color: Colors.grey, size: 20),
                              const SizedBox(width: 10),
                              Text(phone, style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.email, color: Colors.grey, size: 20),
                              const SizedBox(width: 10),
                              Text(email, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Meal Choices Breakdown Card
                  const Text("ORDERED MEALS & CALCULATION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            itemBuilder: (ctx, i) {
                              var item = items[i];
                              double itemPrice = (item['price'] ?? 0.0).toDouble();
                              int qty = item['quantity'] ?? 1;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("${item['name']} (x$qty)", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                                    Text("Rs. ${itemPrice * qty}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              );
                            },
                          ),
                          const Divider(height: 25, thickness: 1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Total Bill:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text("Rs. $totalAmount", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Live Status Indicator Label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Current Status:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: currentStatus == 'Pending' ? Colors.red[50] : Colors.green[50],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          currentStatus.toUpperCase(),
                          style: TextStyle(color: currentStatus == 'Pending' ? Colors.red : Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // BOTTOM LAYER: Integrated Live Tracking OpenStreetMap View Widget
          Expanded(
            flex: 4,
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.black12, width: 1)),
              ),
              child: lat == 0.0 || lng == 0.0
                  ? const Center(child: Text("Location coordinates matching sync missing..."))
                  : FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(lat, lng),
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.spice_street.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(lat, lng),
                              width: 50,
                              height: 50,
                              child: const Icon(Icons.location_on, color: Colors.orange, size: 45),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      
      // OPTIONAL QUICK ACTION: Status Updater Button for Presentation Appeal
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(10),
        color: Colors.white,
        child: ElevatedButton.icon(
          onPressed: () async {
            // Instantly marks order active and syncs back to Firebase
            await FirebaseFirestore.instance
                .collection('orders')
                .doc(orderSnapshot.id)
                .update({'status': 'Accepted & Out for Delivery'});
            Navigator.pop(context);
          },
          icon: const Icon(Icons.check_circle),
          label: const Text("Accept & Disptach Order"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
    );
  }
}