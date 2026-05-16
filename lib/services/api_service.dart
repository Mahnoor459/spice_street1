import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

class ApiService {
  // CHANGE THIS: 
  // Use 'http://10.0.2.2:3000' for Android Emulator
  // Use 'http://192.168.x.x:3000' (your IPv4) for a real phone
  static const String baseUrl =  "http://192.168.137.1:3000"; 

  // Fetch all food from Node.j
  Future<List<FoodItem>> fetchFoods() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/foods'));
      
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => FoodItem.fromJson(item)).toList();
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Could not connect to backend: $e");
    }
  }

  // Send cart data to Node.js
  Future<void> addToCart(String foodId, int quantity) async {
    await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"foodId": foodId, "quantity": quantity}),
    );
  }
}