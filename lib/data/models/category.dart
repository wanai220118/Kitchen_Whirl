// lib/data/models/category.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 1)
class Category {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  int color;
  
  @HiveField(3)
  String icon;
  
  @HiveField(4)
  String type; // 'meal_type', 'cuisine', 'dietary', 'method', 'difficulty', 'time', 'occasion'
  
  Category({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.type,
  });
  
  Color get colorValue => Color(color);
  
  static List<Category> get defaultCategories => [
    // Meal Types
    Category(id: 'breakfast', name: 'Breakfast', color: 0xFFFF9800, icon: '🥞', type: 'meal_type'),
    Category(id: 'lunch', name: 'Lunch', color: 0xFF4CAF50, icon: '🥗', type: 'meal_type'),
    Category(id: 'dinner', name: 'Dinner', color: 0xFF2196F3, icon: '🍽️', type: 'meal_type'),
    Category(id: 'dessert', name: 'Dessert', color: 0xFFE91E63, icon: '🍰', type: 'meal_type'),
    Category(id: 'snack', name: 'Snack', color: 0xFFFFC107, icon: '🍪', type: 'meal_type'),
    Category(id: 'traditional_dessert', name: 'Traditional Dessert', color: 0xFF795548, icon: '🎂', type: 'meal_type'),
    
    // Cooking Methods
    Category(id: 'no_oven', name: 'No Oven', color: 0xFF607D8B, icon: '🚫', type: 'method'),
    Category(id: 'refrigerator_only', name: 'Refrigerator Only', color: 0xFF00BCD4, icon: '🧊', type: 'method'),
    Category(id: 'stovetop', name: 'Stovetop', color: 0xFFFF5722, icon: '🔥', type: 'method'),
    Category(id: 'microwave', name: 'Microwave', color: 0xFF9C27B0, icon: '📱', type: 'method'),
    Category(id: 'no_cook', name: 'No Cooking', color: 0xFF8BC34A, icon: '🥗', type: 'method'),
    
    // Difficulty
    Category(id: 'easy', name: 'Easy', color: 0xFF4CAF50, icon: '👍', type: 'difficulty'),
    Category(id: 'medium', name: 'Medium', color: 0xFFFF9800, icon: '✌️', type: 'difficulty'),
    Category(id: 'hard', name: 'Hard', color: 0xFFF44336, icon: '💪', type: 'difficulty'),
    
    // Time
    Category(id: 'quick_15', name: 'Under 15 min', color: 0xFF2196F3, icon: '⏱️', type: 'time'),
    Category(id: 'quick_30', name: '15-30 min', color: 0xFF3F51B5, icon: '⏱️', type: 'time'),
    Category(id: 'moderate', name: '30-60 min', color: 0xFF673AB7, icon: '⏱️', type: 'time'),
    Category(id: 'long', name: '60+ min', color: 0xFF9C27B0, icon: '⏱️', type: 'time'),
    
    // Dietary
    Category(id: 'vegetarian', name: 'Vegetarian', color: 0xFF8BC34A, icon: '🥦', type: 'dietary'),
    Category(id: 'vegan', name: 'Vegan', color: 0xFF4CAF50, icon: '🌱', type: 'dietary'),
    Category(id: 'gluten_free', name: 'Gluten-Free', color: 0xFFCDDC39, icon: '🌾', type: 'dietary'),
    
    // Cuisine
    Category(id: 'italian', name: 'Italian', color: 0xFFF44336, icon: '🇮🇹', type: 'cuisine'),
    Category(id: 'asian', name: 'Asian', color: 0xFFFF9800, icon: '🍜', type: 'cuisine'),
    Category(id: 'mexican', name: 'Mexican', color: 0xFF4CAF50, icon: '🇲🇽', type: 'cuisine'),
    Category(id: 'indian', name: 'Indian', color: 0xFFFF5722, icon: '🇮🇳', type: 'cuisine'),
    
    // Occasion
    Category(id: 'everyday', name: 'Everyday', color: 0xFF9E9E9E, icon: '🏠', type: 'occasion'),
    Category(id: 'party', name: 'Party', color: 0xFFE91E63, icon: '🎉', type: 'occasion'),
    Category(id: 'holiday', name: 'Holiday', color: 0xFF2196F3, icon: '🎄', type: 'occasion'),
  ];
}