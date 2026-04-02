// lib/data/repositories/recipe_repository.dart
import 'package:hive/hive.dart';
import '../models/recipe.dart';
import '../models/category.dart';
import '../models/attempt.dart';

class RecipeRepository {
  final Box<Recipe> _recipeBox;
  final Box<Category> _categoryBox;
  final Box<Attempt> _attemptBox;
  
  RecipeRepository({
    required Box<Recipe> recipeBox,
    required Box<Category> categoryBox,
    required Box<Attempt> attemptBox,
  })  : _recipeBox = recipeBox,
        _categoryBox = categoryBox,
        _attemptBox = attemptBox;
  
  // Recipe CRUD operations
  Future<void> addRecipe(Recipe recipe) async {
    await _recipeBox.put(recipe.id, recipe);
  }
  
  Future<void> updateRecipe(Recipe recipe) async {
    await _recipeBox.put(recipe.id, recipe);
  }
  
  Future<void> deleteRecipe(String id) async {
    // Delete associated attempts first
    final attempts = getAttemptsForRecipe(id);
    for (var attempt in attempts) {
      await _attemptBox.delete(attempt.id);
    }
    await _recipeBox.delete(id);
  }
  
  Recipe? getRecipe(String id) {
    return _recipeBox.get(id);
  }
  
  List<Recipe> getAllRecipes() {
    return _recipeBox.values.toList();
  }
  
  List<Recipe> getFilteredRecipes({
    List<String>? categoryIds,
    String? difficulty,
    List<String>? equipment,
    int? maxTime,
    String? searchQuery,
    String? series,
  }) {
    var recipes = getAllRecipes();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      recipes = recipes.where((recipe) =>
          recipe.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          recipe.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
          recipe.ingredients.any((ingredient) =>
              ingredient.toLowerCase().contains(searchQuery.toLowerCase())) ||
          recipe.notes.toLowerCase().contains(searchQuery.toLowerCase())
      ).toList();
    }
    
    if (categoryIds != null && categoryIds.isNotEmpty) {
      recipes = recipes.where((recipe) =>
          categoryIds.any((categoryId) => recipe.categoryIds.contains(categoryId))
      ).toList();
    }
    
    if (difficulty != null) {
      recipes = recipes.where((recipe) => recipe.difficulty == difficulty).toList();
    }
    
    if (equipment != null && equipment.isNotEmpty) {
      recipes = recipes.where((recipe) =>
          equipment.any((eq) => recipe.equipment.contains(eq))
      ).toList();
    }
    
    if (maxTime != null) {
      recipes = recipes.where((recipe) => recipe.totalTime <= maxTime).toList();
    }

    if (series != null && series.isNotEmpty) {
      recipes = recipes.where((recipe) =>
          recipe.series.toLowerCase() == series.toLowerCase()
      ).toList();
    }
    
    return recipes;
  }
  
  // Category operations
  Future<void> initDefaultCategories() async {
    if (_categoryBox.isEmpty) {
      for (var category in Category.defaultCategories) {
        await _categoryBox.put(category.id, category);
      }
    }
  }
  
  List<Category> getAllCategories() {
    return _categoryBox.values.toList();
  }
  
  List<Category> getCategoriesByType(String type) {
    return _categoryBox.values.where((cat) => cat.type == type).toList();
  }
  
  Category? getCategory(String id) {
    return _categoryBox.get(id);
  }
  
  // Attempt operations
  Future<void> addAttempt(Attempt attempt) async {
    await _attemptBox.put(attempt.id, attempt);
  }
  
  Future<void> updateAttempt(Attempt attempt) async {
    await _attemptBox.put(attempt.id, attempt);
  }
  
  Future<void> deleteAttempt(String id) async {
    await _attemptBox.delete(id);
  }
  
  List<Attempt> getAttemptsForRecipe(String recipeId) {
    return _attemptBox.values
        .where((attempt) => attempt.recipeId == recipeId)
        .toList();
  }
  
  List<Attempt> getAllAttempts() {
    return _attemptBox.values.toList();
  }
}