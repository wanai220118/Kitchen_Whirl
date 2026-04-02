// lib/data/models/recipe.dart
import 'package:hive/hive.dart';

part 'recipe.g.dart';

@HiveType(typeId: 0)
class Recipe {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  String description;
  
  @HiveField(3)
  List<String> ingredients;
  
  @HiveField(4)
  List<String> instructions;
  
  @HiveField(5)
  int prepTime; // in minutes
  
  @HiveField(6)
  int cookTime; // in minutes
  
  @HiveField(7)
  List<String> categoryIds;
  
  @HiveField(8)
  String difficulty; // 'easy', 'medium', 'hard'
  
  @HiveField(9)
  List<String> equipment; // ['refrigerator', 'stove', 'microwave', 'no-oven']
  
  @HiveField(10)
  List<String> imagePaths;
  
  @HiveField(11)
  DateTime createdAt;
  
  @HiveField(12)
  DateTime updatedAt;
  
  @HiveField(13)
  String notes;
  
  @HiveField(14)
  int servings;

  // Series/collection (e.g. chef name or recipe series)
  @HiveField(15)
  String series;
  
  Recipe({
    required this.id,
    required this.title,
    this.description = '',
    this.ingredients = const [],
    this.instructions = const [],
    this.prepTime = 0,
    this.cookTime = 0,
    this.categoryIds = const [],
    this.difficulty = 'easy',
    this.equipment = const [],
    this.imagePaths = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.notes = '',
    this.servings = 1,
    this.series = '',
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();
  
  // Helper methods
  int get totalTime => prepTime + cookTime;
  
  bool hasEquipment(String equipmentType) => equipment.contains(equipmentType);
  
  bool hasCategory(String categoryId) => categoryIds.contains(categoryId);
  
  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? ingredients,
    List<String>? instructions,
    int? prepTime,
    int? cookTime,
    List<String>? categoryIds,
    String? difficulty,
    List<String>? equipment,
    List<String>? imagePaths,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    int? servings,
    String? series,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? List.from(this.ingredients),
      instructions: instructions ?? List.from(this.instructions),
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      categoryIds: categoryIds ?? List.from(this.categoryIds),
      difficulty: difficulty ?? this.difficulty,
      equipment: equipment ?? List.from(this.equipment),
      imagePaths: imagePaths ?? List.from(this.imagePaths),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      notes: notes ?? this.notes,
      servings: servings ?? this.servings,
      series: series ?? this.series,
    );
  }
}