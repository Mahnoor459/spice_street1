class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',

      // FIXED HERE
      price: double.tryParse(json['price'].toString()) ?? 0.0,

      image: json['image'] ?? '',
      category: json['category'] ?? '',
    );
  }
}