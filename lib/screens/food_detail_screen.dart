import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/food_provider.dart';

class FoodDetailScreen extends StatefulWidget {
  @override
  _FoodDetailScreenState createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final food = ModalRoute.of(context)!.settings.arguments as FoodItem;
    final cartProvider = Provider.of<FoodProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(food.name, style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.orange,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Image.network(food.image, height: 300, width: double.infinity, fit: BoxFit.cover, 
            errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 100)),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(food.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                      Text("Rs. ${food.price}", style: TextStyle(fontSize: 22, color: Colors.orange, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 15),
                  Text(food.description, style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.4)),
                  Spacer(),
                  // QUANTITY SELECTOR
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(onPressed: () { if(quantity > 1) setState(() => quantity--); }, icon: Icon(Icons.remove_circle_outline, color: Colors.orange, size: 30)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text("$quantity", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      IconButton(onPressed: () => setState(() => quantity++), icon: Icon(Icons.add_circle_outline, color: Colors.orange, size: 30)),
                    ],
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        cartProvider.addToCartLocal(food, quantity);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added $quantity ${food.name} to cart!")));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      child: Text("Add to Cart", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}