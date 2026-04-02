// lib/app/app.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import '../presentation/providers/auth_provider.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/onboarding_screen.dart';

class KitchenWhirlApp extends StatelessWidget {
  const KitchenWhirlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kitchen Whirl',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          // Show login screen if not logged in
          if (!authProvider.isLoggedIn) {
            return const LoginScreen();
          }
          // Show onboarding if needed
          if (authProvider.needsOnboarding) {
            return const OnboardingScreen();
          }
          // Show home screen if logged in
          return const HomeScreen();
        },
      ),
    );
  }
}