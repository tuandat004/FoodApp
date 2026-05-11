import 'package:firebase_auth/firebase_auth.dart';

/// AuthService - Xử lý tất cả các tác vụ xác thực với Firebase Auth
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Lấy user hiện tại đang đăng nhập
  User? get currentUser => _auth.currentUser;

  /// Stream theo dõi trạng thái đăng nhập
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────
  // Đăng nhập bằng email và password
  // ─────────────────────────────────────────────
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      // Ném lại với message dễ hiểu
      throw _handleAuthException(e);
    }
  }

  // ─────────────────────────────────────────────
  // Đăng ký tài khoản mới
  // ─────────────────────────────────────────────
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─────────────────────────────────────────────
  // Gửi email đặt lại mật khẩu
  // ─────────────────────────────────────────────
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─────────────────────────────────────────────
  // Đăng xuất
  // ─────────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ─────────────────────────────────────────────
  // Xử lý lỗi Firebase Auth → message tiếng Việt
  // ─────────────────────────────────────────────
  Exception _handleAuthException(FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'user-not-found':
        message = 'Không tìm thấy tài khoản với email này.';
        break;
      case 'wrong-password':
        message = 'Mật khẩu không đúng.';
        break;
      case 'email-already-in-use':
        message = 'Email này đã được sử dụng.';
        break;
      case 'invalid-email':
        message = 'Email không hợp lệ.';
        break;
      case 'weak-password':
        message = 'Mật khẩu quá yếu. Hãy dùng ít nhất 6 ký tự.';
        break;
      case 'too-many-requests':
        message = 'Quá nhiều yêu cầu. Vui lòng thử lại sau.';
        break;
      case 'invalid-credential':
        message = 'Email hoặc mật khẩu không đúng.';
        break;
      default:
        message = e.message ?? 'Đã xảy ra lỗi. Vui lòng thử lại.';
    }
    return Exception(message);
  }
}
