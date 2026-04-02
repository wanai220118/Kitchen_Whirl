// lib/presentation/providers/category_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/category.dart';
import '../../data/repositories/category_repository.dart';

class CategoryProvider with ChangeNotifier {
  late CategoryRepository _repository;
  List<Category> _categories = [];
  
  List<Category> get categories => _categories;
  
  CategoryProvider() {
    _initRepository();
  }
  
  void _initRepository() {
    _repository = CategoryRepository(
      categoryBox: Hive.box<Category>('categories'),
    );
    _loadCategories();
  }
  
  Future<void> _loadCategories() async {
    await _repository.initDefaultCategories();
    _categories = _repository.getAllCategories();
    notifyListeners();
  }
  
  // Add new category (admin only)
  Future<void> addCategory(Category category) async {
    await _repository.addCategory(category);
    _categories = _repository.getAllCategories();
    notifyListeners();
  }
  
  // Update category (admin only)
  Future<void> updateCategory(Category category) async {
    await _repository.updateCategory(category);
    _categories = _repository.getAllCategories();
    notifyListeners();
  }
  
  // Delete category (admin only)
  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    _categories = _repository.getAllCategories();
    notifyListeners();
  }
  
  // Get categories by type
  List<Category> getCategoriesByType(String type) {
    return _repository.getCategoriesByType(type);
  }
  
  // Get all category types
  List<String> getAllCategoryTypes() {
    return _repository.getAllCategoryTypes();
  }
  
  // Refresh categories
  Future<void> refreshCategories() async {
    _categories = _repository.getAllCategories();
    notifyListeners();
  }
}
