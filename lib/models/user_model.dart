import 'dart:convert';
import 'package:uuid/uuid.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String password; // سيتم تشفيره
  final String fullName;
  final String userNumber; // رقم المستخدم من 10 أرقام
  final String? profileImagePath;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;
  final bool isOnline;

  User({
    String? id,
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    String? userNumber,
    this.profileImagePath,
    DateTime? createdAt,
    this.lastLoginAt,
    this.isActive = true,
    this.isOnline = false,
  }) : id = id ?? const Uuid().v4(),
       userNumber = userNumber ?? _generateUserNumber(),
       createdAt = createdAt ?? DateTime.now();

  // توليد رقم مستخدم عشوائي من 10 أرقام
  static String _generateUserNumber() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return random.toString().substring(0, 10).padLeft(10, '0');
  }

  // إنشاء نسخة محدثة من المستخدم
  User copyWith({
    String? username,
    String? email,
    String? password,
    String? fullName,
    String? userNumber,
    String? profileImagePath,
    DateTime? lastLoginAt,
    bool? isActive,
    bool? isOnline,
  }) {
    return User(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      userNumber: userNumber ?? this.userNumber,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
      isOnline: isOnline ?? this.isOnline,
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
      'userNumber': userNumber,
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isActive': isActive,
      'isOnline': isOnline,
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
      userNumber: map['userNumber'],
      profileImagePath: map['profileImagePath'],
      createdAt: DateTime.parse(map['createdAt']),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'])
          : null,
      isActive: map['isActive'] ?? true,
      isOnline: map['isOnline'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));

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
