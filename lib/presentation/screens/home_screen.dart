// lib/presentation/screens/home_screen.dart
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/presentation/providers/auth_provider.dart';
import 'package:kitchen_whirl/presentation/providers/favorites_provider.dart';
import 'package:kitchen_whirl/utils/constants.dart';
import 'recipe_list_screen.dart';
import 'categories_screen.dart';
import 'add_edit_recipe_screen.dart';
import 'filter_screen.dart';
import 'manage_categories_screen.dart';
import 'login_screen.dart';
import 'recipe_detail_screen.dart';
import 'favorites_screen.dart';
import 'shopping_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _headerAnimController;
  late AnimationController _bgAnimController;
  late Animation<double> _headerFade;
  late Animation<double> _headerSlide;
  late Animation<double> _bgAnim;

  static const Color _accent = Color(0xFFFF6B35);
  static const Color _bgColor = Color(0xFFFFF3EE);

  @override
  void initState() {
    super.initState();

    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _bgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_bgAnimController);

    _headerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );
    _headerSlide = Tween<double>(begin: -30, end: 0).animate(
      CurvedAnimation(
          parent: _headerAnimController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _bgAnimController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = Provider.of<RecipeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final recipeCount = recipeProvider.recipes.length;
    final recentRecipes = recipeProvider.recipes.take(3).toList();
    final isAdmin = authProvider.isAdmin;
    final username = authProvider.currentUser?.username ?? 'Chef';
    
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Animated background orbs
          AnimatedBuilder(
            animation: _bgAnim,
            builder: (context, _) {
              final t = _bgAnim.value;
              return Stack(
                children: [
                  Positioned(
                    top: -60 + (t * 15),
                    right: -70 + (t * 12),
                    child: _Orb(size: 240, color: _accent.withOpacity(0.09)),
                  ),
                  Positioned(
                    top: 160 + (math.sin(t * math.pi) * 8),
                    left: -40,
                    child: _Orb(size: 160, color: _accent.withOpacity(0.06)),
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Custom AppBar header
                SliverToBoxAdapter(
                  child: AnimatedBuilder(
                    animation: _headerAnimController,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _headerSlide.value),
                      child: Opacity(opacity: _headerFade.value, child: child),
                    ),
                    child: _Header(
                      greeting: _greeting(),
                      username: username,
                      isAdmin: isAdmin,
                      recipeCount: recipeCount,
                      authProvider: authProvider,
                      context: context,
                    ),
                  ),
                ),

                // Stats row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _StatsRow(
                      recipeProvider: recipeProvider,
                ),
              ),
            ),
            
                const SliverToBoxAdapter(child: SizedBox(height: 28)),

                // Quick Actions
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: _accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
              'Quick Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _QuickActionsGrid(
                      recipeProvider: recipeProvider,
                      isAdmin: isAdmin,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 28)),

                // Recent Recipes header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _accent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Recent Recipes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A2E),
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                                builder: (_) => const RecipeListScreen()),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'See All',
                              style: TextStyle(
                                color: _accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // Recent recipes list
                if (recipeCount == 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _EmptyRecipes(isAdmin: isAdmin),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final recipe = recentRecipes[index];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                          child: _RecipeCard(
                            recipe: recipe,
                            onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailScreen(recipeId: recipe.id),
                              ),
                            ),
                      ),
                    );
                  },
                      childCount: recentRecipes.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddEditRecipeScreen()),
                ),
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                elevation: 0,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'Add Recipe',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            )
          : null,
    );
  }
}

// ─── Header Widget ────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String greeting;
  final String username;
  final bool isAdmin;
  final int recipeCount;
  final AuthProvider authProvider;
  final BuildContext context;

  const _Header({
    required this.greeting,
    required this.username,
    required this.isAdmin,
    required this.recipeCount,
    required this.authProvider,
    required this.context,
  });

  static const Color _accent = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: greeting + logo
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.restaurant_menu_rounded,
                          size: 14, color: _accent),
                      const SizedBox(width: 6),
                      const Text(
                        'Kitchen Whirl',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _accent,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$greeting,',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
          ),

          // Right: avatar + menu
          Column(
            children: [
              PopupMenuButton<int>(
                offset: const Offset(0, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        username.isNotEmpty
                            ? username[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: _accent,
                        ),
                      ),
                      if (isAdmin)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2ECC71),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                itemBuilder: (_) => [
                  PopupMenuItem<int>(
                    value: 0,
                    enabled: false,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _accent.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child:
                              const Icon(Icons.person_rounded, color: _accent, size: 16),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E),
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              isAdmin ? 'Administrator' : 'Member',
                              style: TextStyle(
                                fontSize: 11,
                                color: isAdmin
                                    ? const Color(0xFF2ECC71)
                                    : Colors.grey[400],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isAdmin) ...[
                    const PopupMenuDivider(),
                    PopupMenuItem<int>(
                      value: 2,
                      child: Row(
                        children: const [
                          Icon(Icons.category_rounded,
                              size: 18, color: Color(0xFF1A1A2E)),
                          SizedBox(width: 10),
                          Text('Manage Categories'),
                        ],
                      ),
                    ),
                  ],
                  const PopupMenuDivider(),
                  PopupMenuItem<int>(
                    value: 1,
                    child: Row(
                      children: const [
                        Icon(Icons.logout_rounded,
                            size: 18, color: Color(0xFFE74C3C)),
                        SizedBox(width: 10),
                        Text('Logout',
                            style: TextStyle(color: Color(0xFFE74C3C))),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 1) {
                    await authProvider.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                      );
                    }
                  } else if (value == 2 && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ManageCategoriesScreen()),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final RecipeProvider recipeProvider;

  const _StatsRow({required this.recipeProvider});

  @override
  Widget build(BuildContext context) {
    final totalRecipes = recipeProvider.recipes.length;
    final favoriteIds =
        Provider.of<FavoritesProvider>(context).getFavoriteIds();
    final favoriteCount = recipeProvider.recipes
        .where((r) => favoriteIds.contains(r.id))
        .length;
    final quickMeals =
        recipeProvider.recipes.where((r) => r.prepTime + r.cookTime <= 30).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _StatItem(
            icon: Icons.menu_book_rounded,
            value: '$totalRecipes',
            label: 'Recipes',
          ),
          _Divider(),
          _StatItem(
            icon: Icons.favorite_rounded,
            value: '$favoriteCount',
            label: 'Favorites',
          ),
          _Divider(),
          _StatItem(
            icon: Icons.timer_rounded,
            value: '$quickMeals',
            label: 'Quick Meals',
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.25),
    );
  }
}

// ─── Quick Actions Grid ───────────────────────────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  final RecipeProvider recipeProvider;
  final bool isAdmin;

  const _QuickActionsGrid(
      {required this.recipeProvider, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(
        icon: Icons.search_rounded,
        label: 'Browse',
        color: const Color(0xFF3498DB),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const RecipeListScreen())),
      ),
      _ActionData(
        icon: Icons.favorite_rounded,
        label: 'Favorites',
        color: const Color(0xFFE74C3C),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FavoritesScreen())),
      ),
      _ActionData(
        icon: Icons.category_rounded,
        label: 'Categories',
        color: const Color(0xFF2ECC71),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CategoriesScreen())),
      ),
      _ActionData(
        icon: Icons.shopping_cart_rounded,
        label: 'Shopping',
        color: const Color(0xFFFF6B35),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ShoppingListScreen())),
      ),
      _ActionData(
        icon: Icons.tune_rounded,
        label: 'Filters',
        color: const Color(0xFF9B59B6),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FilterScreen())),
      ),
      _ActionData(
        icon: Icons.bolt_rounded,
        label: 'Quick Meals',
        color: const Color(0xFF1ABC9C),
        onTap: () {
          recipeProvider.setMaxTime(30);
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const RecipeListScreen()));
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.95,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final a = actions[index];
        return _ActionCard(data: a);
      },
    );
  }
}

class _ActionData {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionData(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
}

class _ActionCard extends StatelessWidget {
  final _ActionData data;

  const _ActionCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: data.color.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: data.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(data.icon, color: data.color, size: 24),
            ),
            const SizedBox(height: 10),
              Text(
              data.label,
                textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recipe Card ──────────────────────────────────────────────────────────────

class _RecipeCard extends StatelessWidget {
  final dynamic recipe;
  final VoidCallback onTap;

  const _RecipeCard({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final totalTime = recipe.prepTime + recipe.cookTime;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35).withOpacity(0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image / icon
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: recipe.imagePaths.isNotEmpty
                  ? Image.file(
                      File(recipe.imagePaths.first),
                      width: 90,
                      height: 84,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 90,
                      height: 84,
                      color: const Color(0xFFFF6B35).withOpacity(0.08),
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: Color(0xFFFF6B35),
                        size: 32,
                      ),
                    ),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.timer_rounded,
                            size: 13, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '$totalTime min',
                style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (recipe.isFavorite) ...[
                          const SizedBox(width: 10),
                          const Icon(Icons.favorite_rounded,
                              size: 13, color: Color(0xFFE74C3C)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Arrow
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Color(0xFFFF6B35),
                ),
                ),
              ),
            ],
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyRecipes extends StatelessWidget {
  final bool isAdmin;

  const _EmptyRecipes({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Color(0xFFFF6B35),
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No recipes yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAdmin
                ? 'Tap the button below to add your first recipe!'
                : 'No recipes have been added yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Background Orb ───────────────────────────────────────────────────────────

class _Orb extends StatelessWidget {
  final double size;
  final Color color;

  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}