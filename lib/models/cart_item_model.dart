import 'food_model.dart';

/// Model đại diện cho một item trong giỏ hàng
class CartItemModel {
  final FoodModel food;
  int quantity;

  CartItemModel({
    required this.food,
    this.quantity = 1,
  });

  /// Tổng tiền của item này (giá × số lượng)
  double get totalPrice => food.price * quantity;

  @override
  String toString() =>
      'CartItemModel(food: ${food.name}, quantity: $quantity, total: $totalPrice)';
}
