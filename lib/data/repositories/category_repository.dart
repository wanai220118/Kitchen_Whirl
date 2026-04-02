// lib/data/repositories/category_repository.dart
import 'package:hive/hive.dart';
import '../models/category.dart';
import '../../utils/helpers.dart';

class CategoryRepository {
  final Box<Category> _categoryBox;
  
  CategoryRepository({
    required Box<Category> categoryBox,
  }) : _categoryBox = categoryBox;
  
  // Initialize default categories
  Future<void> initDefaultCategories() async {
    if (_categoryBox.isEmpty) {
      for (var category in Category.defaultCategories) {
        await _categoryBox.put(category.id, category);
      }
    }
  }
  
  // Get all categories
  List<Category> getAllCategories() {
    return _categoryBox.values.toList();
  }
  
  // Get categories by type
  List<Category> getCategoriesByType(String type) {
    return _categoryBox.values.where((cat) => cat.type == type).toList();
  }
  
  // Get category by ID
  Category? getCategory(String id) {
    return _categoryBox.get(id);
  }
  
  // Add new category (auto-saved)
  Future<void> addCategory(Category category) async {
    await _categoryBox.put(category.id, category);
  }
  
  // Update category
  Future<void> updateCategory(Category category) async {
    await _categoryBox.put(category.id, category);
  }
  
  // Delete category
  Future<void> deleteCategory(String id) async {
    await _categoryBox.delete(id);
  }
  
  // Check if category exists
  bool categoryExists(String id) {
    return _categoryBox.containsKey(id);
  }
  
  // Get all category types
  List<String> getAllCategoryTypes() {
    return _categoryBox.values.map((cat) => cat.type).toSet().toList();
  }
}
