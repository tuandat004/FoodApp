import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'store/app_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/cuisine_screen.dart';
import 'screens/food_list_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/payment_success_screen.dart';

/// Entry point của ứng dụng
void main() async {
  // Đảm bảo Flutter binding đã được khởi tạo trước khi dùng async
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // Bọc toàn bộ app bằng ChangeNotifierProvider để quản lý state toàn cục
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const RestaurantApp(),
    ),
  );
}

/// Root widget của ứng dụng
class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant App',
      debugShowCheckedModeBanner: false,

      // Theme chính với màu đỏ (#E53935)
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          primary: const Color(0xFFE53935),
        ),
        primaryColor: const Color(0xFFE53935),
        fontFamily: 'Roboto',

        // AppBar theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE53935),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),

        // ElevatedButton theme mặc định
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Input decoration theme
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE53935), width: 2),
          ),
        ),
      ),

      // Route ban đầu
      initialRoute: '/',

      // Định nghĩa các routes của ứng dụng
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/cuisine': (context) => const CuisineScreen(),
        '/food-list': (context) => const FoodListScreen(),
        '/cart': (context) => const CartScreen(),
        '/payment-success': (context) => const PaymentSuccessScreen(),
      },
    );
  }
}
