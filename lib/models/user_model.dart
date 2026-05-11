/// Model đại diện cho người dùng trong ứng dụng
class UserModel {
  final String email;
  final String fullName;
  final String password;

  UserModel({
    required this.email,
    required this.fullName,
    required this.password,
  });

  /// Tạo UserModel từ Map (dữ liệu từ Firestore)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      password: map['password'] ?? '',
    );
  }

  /// Chuyển UserModel thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'password': password,
    };
  }

  @override
  String toString() => 'UserModel(email: $email, fullName: $fullName)';
}
