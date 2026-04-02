// lib/presentation/providers/favorites_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/user.dart';
import '../../presentation/providers/auth_provider.dart';

class FavoritesProvider with ChangeNotifier {
  final Box _settingsBox;
  final AuthProvider _authProvider;
  
  FavoritesProvider({
    required Box settingsBox,
    required AuthProvider authProvider,
  })  : _settingsBox = settingsBox,
        _authProvider = authProvider;
  
  String _getFavoritesKey() {
    final userId = _authProvider.currentUser?.id ?? '';
    return 'favorites_$userId';
  }
  
  List<String> getFavoriteIds() {
    final key = _getFavoritesKey();
    final favorites = _settingsBox.get(key, defaultValue: <String>[]) as List<dynamic>;
    return favorites.cast<String>();
  }
  
  bool isFavorite(String recipeId) {
    return getFavoriteIds().contains(recipeId);
  }
  
  Future<void> toggleFavorite(String recipeId) async {
    final key = _getFavoritesKey();
    final favorites = List<String>.from(getFavoriteIds());
    
    if (favorites.contains(recipeId)) {
      favorites.remove(recipeId);
    } else {
      favorites.add(recipeId);
    }
    
    await _settingsBox.put(key, favorites);
    notifyListeners();
  }
  
  Future<void> addFavorite(String recipeId) async {
    if (!isFavorite(recipeId)) {
      await toggleFavorite(recipeId);
    }
  }
  
  Future<void> removeFavorite(String recipeId) async {
    if (isFavorite(recipeId)) {
      await toggleFavorite(recipeId);
    }
  }
  
  void refresh() {
    notifyListeners();
  }
}
