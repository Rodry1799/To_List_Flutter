import 'package:uuid/uuid.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String password; // سيتم تشفيره
  final String fullName;
  final String? profileImagePath;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;

  User({
    String? id,
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    this.profileImagePath,
    DateTime? createdAt,
    this.lastLoginAt,
    this.isActive = true,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  // إنشاء نسخة محدثة من المستخدم
  User copyWith({
    String? username,
    String? email,
    String? password,
    String? fullName,
    String? profileImagePath,
    DateTime? lastLoginAt,
    bool? isActive,
  }) {
    return User(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
    );
  }

  // تحويل المستخدم إلى Map للتخزين
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'fullName': fullName,
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  // إنشاء مستخدم من Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
      fullName: map['fullName'],
      profileImagePath: map['profileImagePath'],
      createdAt: DateTime.parse(map['createdAt']),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'])
          : null,
      isActive: map['isActive'] ?? true,
    );
  }

  // للعرض في واجهة المستخدم (بدون كلمة المرور)
  Map<String, dynamic> toDisplayMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'fullName': fullName,
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, email: $email, fullName: $fullName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
