import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import '../models/food_item.dart';
import 'order_history_screen.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; // Session clear karne ke liye essential link

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  String selectedCategory = "All";

  @override
  void initState() {
    super.initState();
    // AUTO-FETCH DATA IMMEDIATELY ON SCREEN BOOT UP
    Future.delayed(Duration.zero, () {
      Provider.of<FoodProvider>(context, listen: false).getFoods();
    });
  }

  Future<void> _onRefresh(BuildContext context) async {
    final foodData = Provider.of<FoodProvider>(context, listen: false);
    await foodData.getFoods(); 
  }

  @override
  Widget build(BuildContext context) {
    final foodData = Provider.of<FoodProvider>(context);

    final filteredItems = foodData.items.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(searchQuery.toLowerCase());
      if (searchQuery.isNotEmpty) {
        return matchesSearch;
      } else {
        final matchesCategory = selectedCategory == "All" || item.category == selectedCategory;
        return matchesCategory;
      }
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange), 
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Deliver to:", style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text("Islamabad", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.orange),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
                color: Colors.orange,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 45, color: Colors.orange),
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Spice Street Customer",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.home_outlined, color: Colors.orange),
                title: const Text("Home Marketplace", style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.history_outlined, color: Colors.orange),
                title: const Text("My Order History", style: TextStyle(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context); 
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                  );
                },
              ),
              
              // INJECTED HERE: Safe account switching utility boundary
              const Divider(thickness: 1),
              ListTile(
                leading: const Icon(Icons.logout_outlined, color: Colors.red),
                title: const Text("Logout / Switch Account", style: TextStyle(fontWeight: FontWeight.w500, color: Colors.red)),
                onTap: () async {
                  await FirebaseAuth.instance.signOut(); // Kills local session instance execution
                  Navigator.pushReplacementNamed(context, '/login'); // Redirects window interface gateway
                },
              ),
            ],
          ),
        ),
      ),
      
      body: foodData.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : RefreshIndicator(
              color: Colors.orange,
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        onChanged: (value) => setState(() => searchQuery = value),
                        decoration: InputDecoration(
                          hintText: "Search for Biryani, Burger...",
                          prefixIcon: const Icon(Icons.search, color: Colors.orange),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _catIcon(Icons.restaurant, "All"),
                          _catIcon(Icons.set_meal, "Biryani"),
                          _catIcon(Icons.lunch_dining, "Fast Food"),
                          _catIcon(Icons.local_pizza, "Pizza"),
                          _catIcon(Icons.local_drink, "Drinks"),
                        ],
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Popular Near You", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),

                    filteredItems.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.0),
                              child: Text("No items found. Check server!"),
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: filteredItems.length,
                            itemBuilder: (ctx, i) => _foodCard(context, filteredItems[i]),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _catIcon(IconData icon, String label) {
    bool isSelected = selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = label),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: isSelected ? Colors.orange : Colors.grey[100],
              child: Icon(icon, color: isSelected ? Colors.white : Colors.orange),
            ),
            const SizedBox(height: 5),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _foodCard(BuildContext context, FoodItem food) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/detail', arguments: food),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                child: food.image.isNotEmpty
                    ? Image.network(food.image, width: double.infinity, fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.fastfood, size: 50, color: Colors.grey)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text("Rs. ${food.price}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}