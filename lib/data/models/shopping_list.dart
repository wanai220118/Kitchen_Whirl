// lib/data/models/shopping_list.dart
import 'package:hive/hive.dart';

part 'shopping_list.g.dart';

@HiveType(typeId: 4)
class ShoppingList {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  List<String> ingredients;
  
  @HiveField(3)
  List<String> recipeIds; // IDs of recipes included in this list
  
  @HiveField(4)
  DateTime createdAt;
  
  @HiveField(5)
  bool isCompleted;
  
  ShoppingList({
    required this.id,
    required this.name,
    this.ingredients = const [],
    this.recipeIds = const [],
    DateTime? createdAt,
    this.isCompleted = false,
  }) : createdAt = createdAt ?? DateTime.now();
  
  ShoppingList copyWith({
    String? id,
    String? name,
    List<String>? ingredients,
    List<String>? recipeIds,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      ingredients: ingredients ?? List.from(this.ingredients),
      recipeIds: recipeIds ?? List.from(this.recipeIds),
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
