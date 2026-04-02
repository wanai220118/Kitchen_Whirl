// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'data/models/recipe.dart';
import 'data/models/category.dart';
import 'data/models/attempt.dart';
import 'data/models/user.dart';
import 'data/models/shopping_list.dart';
import 'presentation/providers/recipe_provider.dart';
import 'presentation/providers/category_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/favorites_provider.dart';
import 'presentation/providers/shopping_list_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(RecipeAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(AttemptAdapter());
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(ShoppingListAdapter());
  
  // Open boxes
  await Hive.openBox<Recipe>('recipes');
  await Hive.openBox<Category>('categories');
  await Hive.openBox<Attempt>('attempts');
  await Hive.openBox<User>('users');
  await Hive.openBox<ShoppingList>('shopping_lists');
  await Hive.openBox('settings');
  
  final authProvider = AuthProvider();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(
            settingsBox: Hive.box('settings'),
            authProvider: authProvider,
          ),
        ),
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(
          create: (_) => ShoppingListProvider(
            shoppingListBox: Hive.box<ShoppingList>('shopping_lists'),
          ),
        ),
      ],
      child: const KitchenWhirlApp(),
    ),
  );
}