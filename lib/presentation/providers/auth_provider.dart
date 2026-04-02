// lib/presentation/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  late AuthRepository _repository;
  User? _currentUser;
  bool _isLoading = false;
  bool _hasSeenOnboarding = false;
  
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isUser => _currentUser?.isUser ?? false;
  bool get isLoading => _isLoading;
  bool get needsOnboarding => isLoggedIn && !_hasSeenOnboarding;
  
  AuthProvider() {
    _initRepository();
  }
  
  void _initRepository() {
    _repository = AuthRepository(
      userBox: Hive.box<User>('users'),
      settingsBox: Hive.box('settings'),
    );
    _loadCurrentUser();
  }
  
  Future<void> _loadCurrentUser() async {
    await _repository.initDefaultAdmin();
    _currentUser = _repository.getCurrentUser();
    if (_currentUser != null) {
      _hasSeenOnboarding = _repository.hasSeenOnboarding(_currentUser!.id);
    }
    notifyListeners();
  }
  
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    setState(() => _isLoading = true);
    
    try {
      final user = await _repository.login(
        email: email,
        password: password,
      );
      
      if (user != null) {
        _currentUser = user;
        _hasSeenOnboarding = _repository.hasSeenOnboarding(user.id);
        notifyListeners();
        return true;
      }
      return false;
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    UserRole role = UserRole.user,
  }) async {
    setState(() => _isLoading = true);
    
    try {
      final user = await _repository.register(
        username: username,
        email: email,
        password: password,
        role: role,
      );
      
      if (user != null) {
        // Auto-login after registration
        _currentUser = user;
        await _repository.logout(); // Clear any previous session
        await _repository.login(email: email, password: password);
        _hasSeenOnboarding = _repository.hasSeenOnboarding(user.id);
        notifyListeners();
        return true;
      }
      return false;
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    _hasSeenOnboarding = false;
    notifyListeners();
  }

  Future<void> markOnboardingSeen() async {
    if (_currentUser == null) return;
    await _repository.setHasSeenOnboarding(_currentUser!.id);
    _hasSeenOnboarding = true;
    notifyListeners();
  }
  
  void setState(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}
