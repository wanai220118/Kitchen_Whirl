// lib/utils/constants.dart
class AppConstants {
  static const String appName = 'Kitchen Whirl';
  
  // Storage paths
  static const String recipeImagesDir = 'recipe_images';
  static const String attemptImagesDir = 'attempt_images';
  
  // Time filters
  static final Map<String, int> timeFilters = {
    'Quick (<15 min)': 15,
    'Fast (15-30 min)': 30,
    'Moderate (30-60 min)': 60,
    'Long (>60 min)': 999,
  };
  
  // Equipment options
  static final List<String> equipmentOptions = [
    'refrigerator',
    'stovetop',
    'microwave',
    'oven',
    'blender',
    'mixer',
    'no-cook',
    'steamer',
    'air fryer',
  ];
  
  // Difficulty options
  static final List<String> difficultyOptions = [
    'easy',
    'medium',
    'hard',
  ];
  
  // Date formats
  static const String dateFormatDisplay = 'MMM dd, yyyy';
  static const String dateFormatStorage = 'yyyy-MM-dd';
  
  // Attempt status
  static final List<String> attemptStatusOptions = [
    'Success',
    'Needs Improvement',
    'Failed',
    'Modified',
  ];
  
  // Rating labels
  static final Map<double, String> ratingLabels = {
    0.0: 'Not rated',
    1.0: 'Poor',
    2.0: 'Fair',
    3.0: 'Good',
    4.0: 'Very Good',
    5.0: 'Excellent',
  };
}

class RouteNames {
  static const String home = '/';
  static const String recipeList = '/recipes';
  static const String recipeDetail = '/recipe';
  static const String addRecipe = '/add-recipe';
  static const String editRecipe = '/edit-recipe';
  static const String filter = '/filter';
  static const String categories = '/categories';
  static const String attempts = '/attempts';
}