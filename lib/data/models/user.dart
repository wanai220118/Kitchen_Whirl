// lib/data/models/user.dart
import 'package:hive/hive.dart';

part 'user.g.dart';

enum UserRole {
  admin,
  user,
}

@HiveType(typeId: 3)
class User {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String username;
  
  @HiveField(2)
  final String email;
  
  @HiveField(3)
  final String password; // Stored as a hashed password (SHA-256)
  
  @HiveField(4)
  final int roleIndex; // 0 = admin, 1 = user
  
  @HiveField(5)
  final DateTime createdAt;
  
  User({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.roleIndex,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  UserRole get role => UserRole.values[roleIndex];
  
  bool get isAdmin => role == UserRole.admin;
  bool get isUser => role == UserRole.user;
  
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    int? roleIndex,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      roleIndex: roleIndex ?? this.roleIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
