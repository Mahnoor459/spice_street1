import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
// FIXED HERE: Sahi import path bina last wale '2' ke
import 'package:latlong2/latlong.dart'; 

class TrackOrderScreen extends StatelessWidget {
  final String orderId;

  const TrackOrderScreen({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Live Order"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          
          double lat = 0.0;
          double lng = 0.0;

          if (orderData['latitude'] != null && orderData['longitude'] != null) {
            lat = (orderData['latitude'] is String) ? double.parse(orderData['latitude']) : orderData['latitude'].toDouble();
            lng = (orderData['longitude'] is String) ? double.parse(orderData['longitude']) : orderData['longitude'].toDouble();
          }

          final currentStatus = orderData['status'] ?? 'Pending';

          return Column(
            children: [
              Expanded(
                child: lat == 0.0
                    ? const Center(child: Text("Waiting for order location data synchronization..."))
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
                                child: const Icon(Icons.location_on, color: Colors.orange, size: 40),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.delivery_dining, size: 40, color: Colors.orange),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("Order Status", style: TextStyle(fontSize: 14, color: Colors.grey)),
                          Text(
                            currentStatus,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}