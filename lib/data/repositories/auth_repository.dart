// lib/data/repositories/auth_repository.dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import '../models/user.dart';
import '../../utils/helpers.dart';

class AuthRepository {
  final Box<User> _userBox;
  static const String _currentUserKey = 'current_user_id';
  final Box _settingsBox;
  
  AuthRepository({
    required Box<User> userBox,
    required Box settingsBox,
  })  : _userBox = userBox,
        _settingsBox = settingsBox;

  String _hashPassword(String password) {
    // Simple SHA-256 hash. For stronger security in a real app, add salt/pepper.
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  // Initialize default admin user if no users exist
  Future<void> initDefaultAdmin() async {
    if (_userBox.isEmpty) {
      final adminUser = User(
        id: AppHelpers.generateId(),
        username: 'admin',
        email: 'admin@kitchenwhirl.com',
        password: _hashPassword('admin123'),
        roleIndex: UserRole.admin.index,
      );
      await _userBox.put(adminUser.id, adminUser);
    }
  }
  
  // User registration
  Future<User?> register({
    required String username,
    required String email,
    required String password,
    UserRole role = UserRole.user,
  }) async {
    // Check if email already exists
    final existingUser = _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => User(
        id: '',
        username: '',
        email: '',
        password: '',
        roleIndex: 0,
      ),
    );
    
    if (existingUser.id.isNotEmpty) {
      return null; // Email already exists
    }
    
    final hashedPassword = _hashPassword(password);

    final user = User(
      id: AppHelpers.generateId(),
      username: username,
      email: email,
      password: hashedPassword,
      roleIndex: role.index,
    );
    
    await _userBox.put(user.id, user);
    return user;
  }
  
  // User login
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = _userBox.values.firstWhere(
        (user) => user.email == email,
      );

      final hashedInput = _hashPassword(password);

      // Support both hashed and legacy plain-text passwords (auto-migrate)
      if (user.password == hashedInput) {
        // OK, already hashed
      } else if (user.password == password) {
        // Legacy plain-text password: migrate to hashed
        final updatedUser = user.copyWith(password: hashedInput);
        await _userBox.put(updatedUser.id, updatedUser);
      } else {
        return null; // Wrong password
      }
      
      // Save current user ID
      await _settingsBox.put(_currentUserKey, user.id);
      return user;
    } catch (e) {
      return null; // User not found or wrong password
    }
  }
  
  // Get current user
  User? getCurrentUser() {
    final userId = _settingsBox.get(_currentUserKey);
    if (userId == null) return null;
    return _userBox.get(userId);
  }
  
  // Logout
  Future<void> logout() async {
    await _settingsBox.delete(_currentUserKey);
  }
  
  // Check if user is logged in
  bool isLoggedIn() {
    return getCurrentUser() != null;
  }

  // Onboarding flags
  bool hasSeenOnboarding(String userId) {
    return _settingsBox.get('onboarding_$userId', defaultValue: false) as bool;
  }

  Future<void> setHasSeenOnboarding(String userId) async {
    await _settingsBox.put('onboarding_$userId', true);
  }
}
