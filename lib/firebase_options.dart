// File: firebase_options.dart
// ⚠️ QUAN TRỌNG: File này được tạo tự động bởi lệnh:
//    flutterfire configure
//
// Bạn PHẢI cài đặt FlutterFire CLI và chạy:
//    dart pub global activate flutterfire_cli
//    flutterfire configure
//
// Sau đó file này sẽ được thay thế bằng cấu hình Firebase thực của bạn.
//
// ─────────────────────────────────────────────────────────────────
// HƯỚNG DẪN SETUP FIREBASE:
// 1. Tạo project tại: https://console.firebase.google.com
// 2. Thêm app Android & iOS vào project Firebase
// 3. Cài FlutterFire CLI: dart pub global activate flutterfire_cli
// 4. Chạy: flutterfire configure
// 5. Kích hoạt Authentication (Email/Password) trong Firebase Console
// 6. Tạo Firestore Database (chọn test mode ban đầu)
// ─────────────────────────────────────────────────────────────────

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Các tùy chọn Firebase mặc định cho từng nền tảng.
/// THAY THẾ các giá trị bên dưới bằng cấu hình Firebase thực của bạn
/// sau khi chạy lệnh: flutterfire configure
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ══════════════════════════════════════════════════════════════
  // ⚠️ THAY THẾ TẤT CẢ CÁC GIÁ TRỊ DƯỚI ĐÂY BẰNG CỦA BẠN
  // ══════════════════════════════════════════════════════════════

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAAcKcgVR7t6ugM5A0L0Rq_puuTi7oRrzM',
    appId: '1:321534969841:android:025076c6e5d9c782132650',
    messagingSenderId: '321534969841',
    projectId: 'foodapp-e8e4d',
    storageBucket: 'foodapp-e8e4d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDuFXqFv5JGf3V9_Hgp5hJvIvCRLTZBQnE',
    appId: '1:321534969841:ios:eb184e451ffc03a9132650',
    messagingSenderId: '321534969841',
    projectId: 'foodapp-e8e4d',
    storageBucket: 'foodapp-e8e4d.firebasestorage.app',
    iosBundleId: 'com.restaurant.banDoAn',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCPtmaZ282ewgtUWiz68HNqKEWgELvK0cA',
    appId: '1:321534969841:web:7af993d62beb3b8b132650',
    messagingSenderId: '321534969841',
    projectId: 'foodapp-e8e4d',
    authDomain: 'foodapp-e8e4d.firebaseapp.com',
    storageBucket: 'foodapp-e8e4d.firebasestorage.app',
    measurementId: 'G-HZ619S67DJ',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR-MACOS-API-KEY',                 // ← Thay thế
    appId: 'YOUR-MACOS-APP-ID',                   // ← Thay thế
    messagingSenderId: 'YOUR-SENDER-ID',          // ← Thay thế
    projectId: 'YOUR-PROJECT-ID',                 // ← Thay thế
    storageBucket: 'YOUR-PROJECT-ID.appspot.com', // ← Thay thế
    iosClientId: 'YOUR-MACOS-CLIENT-ID',          // ← Thay thế
    iosBundleId: 'com.restaurant.banDoAn',        // ← Thay thế
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR-WINDOWS-API-KEY',               // ← Thay thế
    appId: 'YOUR-WINDOWS-APP-ID',                 // ← Thay thế
    messagingSenderId: 'YOUR-SENDER-ID',          // ← Thay thế
    projectId: 'YOUR-PROJECT-ID',                 // ← Thay thế
    authDomain: 'YOUR-PROJECT-ID.firebaseapp.com',// ← Thay thế
    storageBucket: 'YOUR-PROJECT-ID.appspot.com', // ← Thay thế
  );
}