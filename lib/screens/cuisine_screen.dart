import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../store/app_provider.dart';
import '../services/firestore_service.dart';

import '../models/category_model.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/cart_icon_badge.dart';

/// CuisineScreen - Màn hình chính sau khi đăng nhập
/// Hiển thị danh mục món ăn dạng GridView
class CuisineScreen extends StatefulWidget {
  const CuisineScreen({super.key});

  @override
  State<CuisineScreen> createState() => _CuisineScreenState();
}

class _CuisineScreenState extends State<CuisineScreen> {
  final _firestoreService = FirestoreService();
  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// Load danh mục từ Firestore
  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _firestoreService.getCategories();

      // Nếu Firestore chưa có dữ liệu → seed dữ liệu mẫu
      if (categories.isEmpty) {
        await _firestoreService.seedCategories();
        await _firestoreService.seedFoods();
        final seeded = await _firestoreService.getCategories();
        if (mounted) {
          setState(() {
            _categories = seeded;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _categories = categories;
            _isLoading = false;
          });
        }
      }

      // Cập nhật categories vào global provider
      if (mounted) {
        context.read<AppProvider>().setCategories(_categories);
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

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final userName = provider.userLogin?['fullName'] ?? 'Khách hàng';

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            title: const Text(
              'Restaurant App',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            elevation: 0,
            actions: [
              // Icon giỏ hàng với badge
              CartIconBadge(
                onTap: () => Navigator.pushNamed(context, '/cart'),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Drawer điều hướng bên trái
          drawer: const CustomDrawer(),

          body: RefreshIndicator(
            onRefresh: _loadCategories,
            color: const Color(0xFFE53935),
            child: CustomScrollView(
              slivers: [
                // Header chào mừng
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFE53935), Color(0xFFEF5350)],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào, $userName! 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hôm nay bạn muốn ăn gì?',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Search bar decorative (UI only)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search,
                                  color: Colors.grey, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Tìm kiếm món ăn...',
                                style: TextStyle(
                                    color: Colors.grey[400], fontSize: 14),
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
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        const Text(
                          'Danh Mục Món Ăn',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_categories.length} loại',
                          style: const TextStyle(
                              color: Color(0xFFE53935), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                // Nội dung chính
                _isLoading
                    ? const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE53935),
                          ),
                        ),
                      )
                    : _errorMessage != null
                        ? SliverFillRemaining(
                            child: _buildErrorWidget(),
                          )
                        : _categories.isEmpty
                            ? const SliverFillRemaining(
                                child: Center(
                                  child: Text('Chưa có danh mục nào'),
                                ),
                              )
                            : SliverPadding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: 0.85,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) => _buildCategoryCard(
                                        _categories[index]),
                                    childCount: _categories.length,
                                  ),
                                ),
                              ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Widget hiển thị lỗi
  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadCategories,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Card hiển thị một danh mục
  Widget _buildCategoryCard(CategoryModel category) {
    return GestureDetector(
      onTap: () {
        // Điều hướng sang FoodListScreen với category được chọn
        Navigator.pushNamed(
          context,
          '/food-list',
          arguments: category,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ảnh category
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: CachedNetworkImage(
                  imageUrl: category.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[100],
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE53935),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[100],
                    child: const Icon(Icons.restaurant,
                        size: 48, color: Colors.grey),
                  ),
                ),
              ),
            ),
            // Tên category
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.arrow_forward_ios,
                          size: 10, color: Color(0xFFE53935)),
                      const SizedBox(width: 4),
                      Text(
                        'Xem thực đơn',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
