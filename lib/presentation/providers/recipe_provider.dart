// lib/presentation/providers/recipe_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:kitchen_whirl/data/models/recipe.dart';
import 'package:kitchen_whirl/data/models/category.dart';
import 'package:kitchen_whirl/data/models/attempt.dart';
import 'package:kitchen_whirl/data/repositories/recipe_repository.dart';
import 'package:kitchen_whirl/utils/helpers.dart';

class RecipeProvider with ChangeNotifier {
  late RecipeRepository _repository;
  List<Recipe> _recipes = [];
  List<Attempt> _attempts = [];
  
  List<Recipe> get recipes => _recipes;
  List<Attempt> get attempts => _attempts;
  
  // Filter states
  List<String> _selectedCategoryIds = [];
  String? _selectedDifficulty;
  List<String> _selectedEquipment = [];
  int? _maxTime;
  String _searchQuery = '';
  String? _selectedSeries;
  
  List<String> get selectedCategoryIds => _selectedCategoryIds;
  String? get selectedDifficulty => _selectedDifficulty;
  List<String> get selectedEquipment => _selectedEquipment;
  int? get maxTime => _maxTime;
  String get searchQuery => _searchQuery;
  String? get selectedSeries => _selectedSeries;
  
  RecipeProvider() {
    _initRepository();
  }
  
  void _initRepository() {
    _repository = RecipeRepository(
      recipeBox: Hive.box<Recipe>('recipes'),
      categoryBox: Hive.box<Category>('categories'),
      attemptBox: Hive.box<Attempt>('attempts'),
    );
    _loadData();
  }
  
  Future<void> _loadData() async {
    await _repository.initDefaultCategories();
    _recipes = _repository.getAllRecipes();
    _attempts = _repository.getAllAttempts();
    notifyListeners();
  }
  
  // Get categories from repository (for backward compatibility)
  List<Category> get categories => _repository.getAllCategories();
  
  // Recipe operations
  Recipe? getRecipe(String id) {
    return _repository.getRecipe(id);
  }
  
  Future<void> addRecipe(Recipe recipe) async {
    await _repository.addRecipe(recipe);
    _recipes = _repository.getAllRecipes();
    notifyListeners();
  }
  
  Future<void> updateRecipe(Recipe recipe) async {
    await _repository.updateRecipe(recipe);
    _recipes = _repository.getAllRecipes();
    notifyListeners();
  }
  
  Future<void> deleteRecipe(String id) async {
    await _repository.deleteRecipe(id);
    _recipes = _repository.getAllRecipes();
    notifyListeners();
  }
  
  // Filter operations
  void setSelectedCategories(List<String> categoryIds) {
    _selectedCategoryIds = categoryIds;
    notifyListeners();
  }
  
  void setSelectedDifficulty(String? difficulty) {
    _selectedDifficulty = difficulty;
    notifyListeners();
  }
  
  void setSelectedEquipment(List<String> equipment) {
    _selectedEquipment = equipment;
    notifyListeners();
  }
  
  void setMaxTime(int? minutes) {
    _maxTime = minutes;
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedSeries(String? series) {
    _selectedSeries = series;
    notifyListeners();
  }
  
  void clearFilters() {
    _selectedCategoryIds = [];
    _selectedDifficulty = null;
    _selectedEquipment = [];
    _maxTime = null;
    _searchQuery = '';
    notifyListeners();
  }
  
  // Get filtered recipes
  List<Recipe> getFilteredRecipes() {
    return _repository.getFilteredRecipes(
      categoryIds: _selectedCategoryIds,
      difficulty: _selectedDifficulty,
      equipment: _selectedEquipment,
      maxTime: _maxTime,
      searchQuery: _searchQuery,
      series: _selectedSeries,
    );
  }
  
  // Get recipes by category
  List<Recipe> getRecipesByCategory(String categoryId) {
    return _recipes.where((recipe) => recipe.categoryIds.contains(categoryId)).toList();
  }
  
  // Attempt operations
  Future<void> addAttempt(Attempt attempt) async {
    await _repository.addAttempt(attempt);
    _attempts = _repository.getAllAttempts();
    notifyListeners();
  }
  
  Future<void> updateAttempt(Attempt attempt) async {
    await _repository.updateAttempt(attempt);
    _attempts = _repository.getAllAttempts();
    notifyListeners();
  }
  
  Future<void> deleteAttempt(String id) async {
    await _repository.deleteAttempt(id);
    _attempts = _repository.getAllAttempts();
    notifyListeners();
  }
  
  List<Attempt> getAttemptsForRecipe(String recipeId) {
    return _repository.getAttemptsForRecipe(recipeId);
  }
  
  // Recipe duplication
  Future<void> duplicateRecipe(Recipe recipe) async {
    final duplicatedRecipe = recipe.copyWith(
      id: AppHelpers.generateId(),
      title: '${recipe.title} (Copy)',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await addRecipe(duplicatedRecipe);
  }
  
  // Scale recipe ingredients
  List<String> scaleIngredients(List<String> ingredients, int originalServings, int newServings) {
    if (originalServings == 0 || newServings == originalServings) {
      return ingredients;
    }
    
    final scaleFactor = newServings / originalServings;
    
    return ingredients.map((ingredient) {
      // Try to parse numbers in the ingredient string and scale them
      // This is a simple implementation - can be enhanced with better parsing
      final regex = RegExp(r'(\d+(?:\.\d+)?)\s*([a-zA-Z]+)?');
      String scaledIngredient = ingredient;
      
      scaledIngredient = scaledIngredient.replaceAllMapped(regex, (match) {
        final number = double.tryParse(match.group(1) ?? '') ?? 0;
        final unit = match.group(2) ?? '';
        final scaledNumber = (number * scaleFactor * 100).round() / 100;
        
        // Format the number nicely
        final formattedNumber = scaledNumber % 1 == 0 
            ? scaledNumber.toInt().toString() 
            : scaledNumber.toStringAsFixed(2).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
        
        return '$formattedNumber${unit.isNotEmpty ? ' $unit' : ''}';
      });
      
      return scaledIngredient;
    }).toList();
  }

  // Refresh data (for pull-to-refresh)
  Future<void> refresh() async {
    await _loadData();
  }

  // Rating helpers (based on attempts)
  double getAverageRating(String recipeId) {
    final recipeAttempts =
        _attempts.where((a) => a.recipeId == recipeId && a.rating > 0).toList();
    if (recipeAttempts.isEmpty) return 0.0;
    final sum = recipeAttempts.fold<double>(0.0, (acc, a) => acc + a.rating);
    return sum / recipeAttempts.length;
  }

  int getRatingCount(String recipeId) {
    return _attempts.where((a) => a.recipeId == recipeId && a.rating > 0).length;
  }
}