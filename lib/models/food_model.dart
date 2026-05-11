/// Model đại diện cho một món ăn
class FoodModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String description;

  FoodModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
  });

  /// Tạo FoodModel từ Map (dữ liệu từ Firestore)
  factory FoodModel.fromMap(String docId, Map<String, dynamic> map) {
    return FoodModel(
      id: docId,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
    );
  }

  /// Chuyển FoodModel thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
    };
  }

  @override
  String toString() => 'FoodModel(id: $id, name: $name, price: $price)';
}
