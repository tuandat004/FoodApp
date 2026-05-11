import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../store/app_provider.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/category_model.dart';
import '../models/food_model.dart';
import '../widgets/cart_icon_badge.dart';
import '../widgets/food_card.dart';

/// FoodListScreen - Màn hình danh sách món ăn theo category
class FoodListScreen extends StatefulWidget {
  const FoodListScreen({super.key});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final _firestoreService = FirestoreService();
  List<FoodModel> _foods = [];
  bool _isLoading = true;
  String? _errorMessage;
  CategoryModel? _category;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lấy category được truyền qua arguments từ navigation
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is CategoryModel && _category == null) {
      _category = args;
      _loadFoods();
    }
  }

  /// Load danh sách món ăn theo category từ Firestore
  Future<void> _loadFoods() async {
    if (_category == null) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final foods =
          await _firestoreService.getFoodsByCategory(_category!.id);
      if (mounted) {
        setState(() {
          _foods = foods;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Không tải được dữ liệu: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    await AuthService().signOut();
    if (context.mounted) {
      context.read<AppProvider>().logout();
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = _category?.name ?? 'Thực Đơn';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // SliverAppBar với ảnh banner
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            title: Text(
              categoryName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            actions: [
              // Icon giỏ hàng với badge
              CartIconBadge(
                onTap: () => Navigator.pushNamed(context, '/cart'),
              ),
              // Nút đăng xuất
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () => _handleLogout(context),
                tooltip: 'Đăng xuất',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Ảnh banner
                  _category?.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: _category!.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: const Color(0xFFE53935),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: const Color(0xFFE53935),
                            child: const Icon(Icons.restaurant,
                                size: 80, color: Colors.white54),
                          ),
                        )
                      : Container(color: const Color(0xFFE53935)),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.6),
                        ],
                      ),
                    ),
                  ),
                  // Thông tin nhà hàng
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$categoryName Restaurant',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          children: [
                            Icon(Icons.location_on,
                                color: Colors.white70, size: 14),
                            SizedBox(width: 4),
                            Text(
                              '123 Đường Ẩm Thực, TP. Hồ Chí Minh',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 14),
                            const SizedBox(width: 4),
                            const Text(
                              '4.8',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 1,
                              height: 12,
                              color: Colors.white38,
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.access_time_rounded,
                                color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            const Text(
                              '20-30 phút',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Thực Đơn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const Spacer(),
                  if (!_isLoading)
                    Text(
                      '${_foods.length} món',
                      style: const TextStyle(
                          color: Color(0xFFE53935), fontSize: 13),
                    ),
                ],
              ),
            ),
          ),

          // Danh sách món ăn
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFE53935)),
              ),
            )
          else if (_errorMessage != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(_errorMessage!,
                        style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadFoods,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            )
          else if (_foods.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.no_food_rounded, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Chưa có món ăn trong danh mục này',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => FoodCard(food: _foods[index]),
                  childCount: _foods.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
