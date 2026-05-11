import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/food_model.dart';
import '../models/category_model.dart';

/// FirestoreService - Xử lý tất cả tác vụ CRUD với Cloud Firestore
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─────────────────────────────────────────────
  // USERS Collection
  // ─────────────────────────────────────────────

  /// Lưu thông tin user mới vào Firestore
  /// Document ID = email của user
  Future<void> createUser(UserModel user) async {
    await _db.collection('USERS').doc(user.email).set(user.toMap());
  }

  /// Lấy thông tin user từ Firestore theo email
  Future<UserModel?> getUserByEmail(String email) async {
    final doc = await _db.collection('USERS').doc(email).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  // ─────────────────────────────────────────────
  // CATEGORIES Collection
  // ─────────────────────────────────────────────

  /// Lấy toàn bộ danh mục món ăn từ Firestore
  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await _db.collection('CATEGORIES').get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromMap(doc.data()))
        .toList();
  }

  /// Stream theo dõi danh mục realtime
  Stream<List<CategoryModel>> getCategoriesStream() {
    return _db.collection('CATEGORIES').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => CategoryModel.fromMap(doc.data())).toList());
  }

  // ─────────────────────────────────────────────
  // FOODS Collection
  // ─────────────────────────────────────────────

  /// Lấy danh sách món ăn theo category
  Future<List<FoodModel>> getFoodsByCategory(String category) async {
    final snapshot = await _db
        .collection('FOODS')
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs
        .map((doc) => FoodModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Lấy toàn bộ danh sách món ăn
  Future<List<FoodModel>> getAllFoods() async {
    final snapshot = await _db.collection('FOODS').get();
    return snapshot.docs
        .map((doc) => FoodModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ─────────────────────────────────────────────
  // Seed dữ liệu mẫu vào Firestore (dùng khi lần đầu chạy)
  // ─────────────────────────────────────────────

  /// Thêm dữ liệu mẫu cho Categories (gọi 1 lần duy nhất)
  Future<void> seedCategories() async {
    final batch = _db.batch();
    final categories = [
      {
        'id': 'chinese',
        'name': 'Chinese',
        'imageUrl':
            'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=400'
      },
      {
        'id': 'south_indian',
        'name': 'South Indian',
        'imageUrl':
            'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=400'
      },
      {
        'id': 'beverages',
        'name': 'Beverages',
        'imageUrl':
            'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=400'
      },
      {
        'id': 'north_indian',
        'name': 'North Indian',
        'imageUrl':
            'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=400'
      },
      {
        'id': 'italian',
        'name': 'Italian',
        'imageUrl':
            'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400'
      },
      {
        'id': 'japanese',
        'name': 'Japanese',
        'imageUrl':
            'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=400'
      },
      {
        'id': 'vietnamese',
        'name': 'Vietnamese',
        'imageUrl':
            'https://images.unsplash.com/photo-1597484661973-ee6cd0b6482c?w=400'
      },
      {
        'id': 'desserts',
        'name': 'Desserts',
        'imageUrl':
            'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400'
      },
    ];

    for (final cat in categories) {
      final ref = _db.collection('CATEGORIES').doc();
      batch.set(ref, cat);
    }
    await batch.commit();
  }

  /// Thêm dữ liệu mẫu cho Foods (gọi 1 lần duy nhất)
  Future<void> seedFoods() async {
    final foods = [
      // Chinese
      {
        'name': 'Dim Sum',
        'category': 'chinese',
        'price': 120.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=400',
        'description': 'Dim sum truyền thống với nhân thịt và tôm thơm ngon'
      },
      {
        'name': 'Kung Pao Chicken',
        'category': 'chinese',
        'price': 150.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1525755662778-989d0524087e?w=400',
        'description': 'Gà xào cay với đậu phộng và ớt khô kiểu Tứ Xuyên'
      },
      {
        'name': 'Spring Rolls',
        'category': 'chinese',
        'price': 80.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1541014741259-de529411b96a?w=400',
        'description': 'Chả giò chiên giòn với nhân rau và thịt'
      },
      // South Indian
      {
        'name': 'Masala Dosa',
        'category': 'south_indian',
        'price': 90.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=400',
        'description': 'Bánh crepe gạo giòn nhân khoai tây sốt masala'
      },
      {
        'name': 'Idli Sambar',
        'category': 'south_indian',
        'price': 70.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=400',
        'description': 'Bánh hấp gạo mềm với súp đậu và rau'
      },
      // Beverages
      {
        'name': 'Mango Lassi',
        'category': 'beverages',
        'price': 60.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1553361371-9b22f78e8b1d?w=400',
        'description': 'Sinh tố sữa chua xoài mát lạnh thơm ngon'
      },
      {
        'name': 'Masala Chai',
        'category': 'beverages',
        'price': 40.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=400',
        'description': 'Trà sữa gia vị thơm nồng kiểu Ấn Độ'
      },
      // North Indian
      {
        'name': 'Butter Chicken',
        'category': 'north_indian',
        'price': 180.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1588166524941-3bf61a9c41db?w=400',
        'description': 'Gà nướng trong sốt cà chua kem mịn thơm bơ'
      },
      {
        'name': 'Naan',
        'category': 'north_indian',
        'price': 50.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1626777553635-be342a22e896?w=400',
        'description': 'Bánh mì naan nướng lò mềm thơm bơ tỏi'
      },
      // Italian
      {
        'name': 'Margherita Pizza',
        'category': 'italian',
        'price': 200.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
        'description': 'Pizza Ý truyền thống với sốt cà chua tươi và phô mai'
      },
      {
        'name': 'Spaghetti Carbonara',
        'category': 'italian',
        'price': 170.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=400',
        'description': 'Mì Ý sốt kem trứng với bacon và phô mai Parmesan'
      },
      // Japanese
      {
        'name': 'Sushi Combo',
        'category': 'japanese',
        'price': 250.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=400',
        'description': 'Combo 8 miếng sushi với cá hồi, cá ngừ và tôm tươi'
      },
      {
        'name': 'Ramen',
        'category': 'japanese',
        'price': 160.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=400',
        'description': 'Mì ramen nước dùng tonkotsu với trứng lòng đào'
      },
      // Vietnamese
      {
        'name': 'Phở Bò',
        'category': 'vietnamese',
        'price': 100.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1597484661973-ee6cd0b6482c?w=400',
        'description': 'Phở bò truyền thống với nước dùng đậm đà'
      },
      {
        'name': 'Bánh Mì',
        'category': 'vietnamese',
        'price': 50.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400',
        'description': 'Bánh mì Việt Nam với thịt nguội và rau thơm'
      },
      // Desserts
      {
        'name': 'Chocolate Lava Cake',
        'category': 'desserts',
        'price': 120.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400',
        'description': 'Bánh socola chảy nóng với nhân kem mềm'
      },
      {
        'name': 'Ice Cream Sundae',
        'category': 'desserts',
        'price': 90.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400',
        'description': 'Kem 3 vị với sốt socola và cherry'
      },
    ];

    final batch = _db.batch();
    for (final food in foods) {
      final ref = _db.collection('FOODS').doc();
      batch.set(ref, food);
    }
    await batch.commit();
  }
}
