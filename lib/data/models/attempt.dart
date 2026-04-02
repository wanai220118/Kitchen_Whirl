// lib/data/models/attempt.dart
import 'package:hive/hive.dart';

part 'attempt.g.dart';

@HiveType(typeId: 2)
class Attempt {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String recipeId;
  
  @HiveField(2)
  DateTime date;
  
  @HiveField(3)
  String notes;
  
  @HiveField(4)
  String? outcomeImagePath;
  
  @HiveField(5)
  double rating;
  
  @HiveField(6)
  List<String> modifications;
  
  Attempt({
    required this.id,
    required this.recipeId,
    DateTime? date,
    this.notes = '',
    this.outcomeImagePath,
    this.rating = 0.0,
    this.modifications = const [],
  }) : date = date ?? DateTime.now();
  
  Attempt copyWith({
    String? id,
    String? recipeId,
    DateTime? date,
    String? notes,
    String? outcomeImagePath,
    double? rating,
    List<String>? modifications,
  }) {
    return Attempt(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      outcomeImagePath: outcomeImagePath ?? this.outcomeImagePath,
      rating: rating ?? this.rating,
      modifications: modifications ?? List.from(this.modifications),
    );
  }
}