import 'package:flutter/foundation.dart';
import '../models/food_model.dart';
import '../models/category_model.dart';
import '../models/cart_item_model.dart';

/// AppProvider - Quản lý state toàn cục của ứng dụng
/// Thay thế useContext của React Native, dùng Provider (ChangeNotifier)
class AppProvider extends ChangeNotifier {
  // ─────────────────────────────────────────────
  // 1. Thông tin người dùng đã đăng nhập
  // ─────────────────────────────────────────────
  Map<String, dynamic>? userLogin;

  /// Cập nhật thông tin user sau khi đăng nhập thành công
  void setUserLogin(Map<String, dynamic> data) {
    userLogin = data;
    notifyListeners();
  }

  /// Đăng xuất: xóa thông tin user và giỏ hàng
  void logout() {
    userLogin = null;
    cart = [];
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // 2. Danh sách món ăn
  // ─────────────────────────────────────────────
  List<FoodModel> foodList = [];

  void setFoodList(List<FoodModel> foods) {
    foodList = foods;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // 3. Danh mục món ăn (Categories)
  // ─────────────────────────────────────────────
  List<CategoryModel> categories = [];

  void setCategories(List<CategoryModel> cats) {
    categories = cats;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // 4. Giỏ hàng
  // ─────────────────────────────────────────────
  List<CartItemModel> cart = [];

  /// Thêm món ăn vào giỏ hàng
  /// Nếu đã có trong giỏ → tăng số lượng, chưa có → thêm mới
  void addToCart(FoodModel food) {
    final existingIndex = cart.indexWhere((item) => item.food.id == food.id);
    if (existingIndex >= 0) {
      cart[existingIndex].quantity++;
    } else {
      cart.add(CartItemModel(food: food));
    }
    notifyListeners();
  }

  /// Cập nhật số lượng item trong giỏ hàng
  /// delta: +1 để tăng, -1 để giảm
  void updateCartItemQuantity(String foodId, int delta) {
    final index = cart.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      cart[index].quantity += delta;
      // Nếu số lượng = 0 thì xóa khỏi giỏ
      if (cart[index].quantity <= 0) {
        cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Xóa hoàn toàn một item khỏi giỏ hàng
  void removeFromCart(String foodId) {
    cart.removeWhere((item) => item.food.id == foodId);
    notifyListeners();
  }

  /// Xóa toàn bộ giỏ hàng (sau khi thanh toán)
  void clearCart() {
    cart = [];
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // 5. Tính toán hóa đơn
  // ─────────────────────────────────────────────

  /// Tổng tiền các món (chưa tính thuế, giảm giá)
  double get itemsTotal =>
      cart.fold(0, (sum, item) => sum + item.totalPrice);

  /// Giảm giá 2%
  double get discount => itemsTotal * 0.02;

  /// Thuế 8%
  double get tax => itemsTotal * 0.08;

  /// Phí giao hàng cố định
  double get deliveryCharge => 30;

  /// Tổng tiền cần thanh toán
  double get totalPay => itemsTotal - discount + tax + deliveryCharge;

  /// Tổng số lượng item trong giỏ hàng (hiển thị badge)
  int get cartItemCount =>
      cart.fold(0, (sum, item) => sum + item.quantity);
}
