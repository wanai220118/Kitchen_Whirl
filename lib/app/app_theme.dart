// lib/app/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Custom color palette
  static const Color darkChocolate = Color(0xFF443025);
  static const Color aloewood = Color(0xFF7F5836);
  static const Color milkTea = Color(0xFFAA7F66);
  static const Color sakura = Color(0xFFEC9C9D);
  static const Color mistyRose = Color(0xFFF2CF2A);
  
  // Theme color assignments
  // Use Milk Tea and Sakura as main brand colors
  static const Color primaryColor = milkTea;    // main primary
  static const Color secondaryColor = sakura;   // main accent / secondary
  static const Color accentColor = sakura;
  static const Color surfaceColor = Colors.white;
  static const Color backgroundColor = mistyRose;
  
  static ThemeData theme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: milkTea,
      error: sakura,
      surface: Colors.white,
      background: backgroundColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onTertiary: Colors.white,
      onError: Colors.white,
      onSurface: darkChocolate,
      onBackground: darkChocolate,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accentColor,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: milkTea),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: milkTea),
      ),
    ),
  );
}