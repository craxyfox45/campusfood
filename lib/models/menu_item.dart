import 'vendor.dart';

class MenuItem {
  final String id;
  final String vendorId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<FoodCategory> categories;
  final bool isAvailable;
  final bool isVegetarian;
  final bool isSpicy;
  final List<String> allergens;
  final int preparationTime; // in minutes
  final double discountPercentage;
  final double discountedPrice;

  MenuItem({
    required this.id,
    required this.vendorId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.categories,
    required this.isAvailable,
    this.isVegetarian = false,
    this.isSpicy = false,
    this.allergens = const [],
    this.preparationTime = 15,
    this.discountPercentage = 0.0,
  }) : discountedPrice = price * (1 - discountPercentage / 100);

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      vendorId: json['vendorId'],
      name: json['name'],
      description: json['description'],
      price: json['price']?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'],
      categories: (json['categories'] as List?)
          ?.map((e) => FoodCategory.values.firstWhere(
                (cat) => cat.toString() == 'FoodCategory.$e',
              ))
          .toList() ?? [],
      isAvailable: json['isAvailable'] ?? true,
      isVegetarian: json['isVegetarian'] ?? false,
      isSpicy: json['isSpicy'] ?? false,
      allergens: List<String>.from(json['allergens'] ?? []),
      preparationTime: json['preparationTime'] ?? 15,
      discountPercentage: json['discountPercentage']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendorId': vendorId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'categories': categories.map((e) => e.toString().split('.').last).toList(),
      'isAvailable': isAvailable,
      'isVegetarian': isVegetarian,
      'isSpicy': isSpicy,
      'allergens': allergens,
      'preparationTime': preparationTime,
      'discountPercentage': discountPercentage,
    };
  }
}
