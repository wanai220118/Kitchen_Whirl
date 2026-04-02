// lib/presentation/providers/shopping_list_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/shopping_list.dart';
import '../../data/models/recipe.dart';
import '../../utils/helpers.dart';

class ShoppingListProvider with ChangeNotifier {
  final Box<ShoppingList> _shoppingListBox;
  List<ShoppingList> _shoppingLists = [];
  
  List<ShoppingList> get shoppingLists => _shoppingLists;
  
  ShoppingListProvider({
    required Box<ShoppingList> shoppingListBox,
  }) : _shoppingListBox = shoppingListBox {
    _loadShoppingLists();
  }
  
  void _loadShoppingLists() {
    _shoppingLists = _shoppingListBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }
  
  // Generate shopping list from recipes
  Future<ShoppingList> createShoppingListFromRecipes({
    required String name,
    required List<Recipe> recipes,
  }) async {
    // Collect all unique ingredients
    final allIngredients = <String>{};
    final recipeIds = <String>[];
    
    for (var recipe in recipes) {
      recipeIds.add(recipe.id);
      allIngredients.addAll(recipe.ingredients);
    }
    
    final shoppingList = ShoppingList(
      id: AppHelpers.generateId(),
      name: name,
      ingredients: allIngredients.toList(),
      recipeIds: recipeIds,
    );
    
    await _shoppingListBox.put(shoppingList.id, shoppingList);
    _loadShoppingLists();
    return shoppingList;
  }
  
  Future<void> addShoppingList(ShoppingList shoppingList) async {
    await _shoppingListBox.put(shoppingList.id, shoppingList);
    _loadShoppingLists();
  }
  
  Future<void> updateShoppingList(ShoppingList shoppingList) async {
    await _shoppingListBox.put(shoppingList.id, shoppingList);
    _loadShoppingLists();
  }
  
  Future<void> deleteShoppingList(String id) async {
    await _shoppingListBox.delete(id);
    _loadShoppingLists();
  }
  
  ShoppingList? getShoppingList(String id) {
    return _shoppingListBox.get(id);
  }
  
  // Toggle ingredient completion
  Future<void> toggleIngredient(String listId, String ingredient) async {
    final list = _shoppingListBox.get(listId);
    if (list == null) return;
    
    // For simplicity, we'll just update the list
    // In a more advanced version, you could track completed ingredients separately
    await updateShoppingList(list);
  }
}
