// lib/presentation/screens/categories_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'recipe_list_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgAnimController;
  late Animation<double> _bgAnim;

  static const Color _accent = Color(0xFFFF6B35);
  static const Color _bgColor = Color(0xFFFFF3EE);

  @override
  void initState() {
    super.initState();
    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    _bgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_bgAnimController);
  }

  @override
  void dispose() {
    _bgAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecipeProvider>(context);
    final categories = provider.categories;

    final categoryGroups = <String, List>{};
    for (var category in categories) {
      categoryGroups.putIfAbsent(category.type, () => []);
      categoryGroups[category.type]!.add(category);
    }

    final totalRecipes = provider.recipes.length;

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
                    top: -70 + (t * 18),
                    right: -70 + (t * 12),
                    child: _Orb(size: 230, color: _accent.withOpacity(0.09)),
                  ),
                  Positioned(
                    bottom: -80 + (t * 15),
                    left: -50 + (t * 8),
                    child: _Orb(size: 260, color: _accent.withOpacity(0.06)),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.45 +
                        (math.sin(t * math.pi) * 10),
                    right: -20,
                    child: _Orb(size: 120, color: _accent.withOpacity(0.07)),
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: _buildHeader(context),
                ),

                // Stats banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    child: _StatsBanner(
                      totalCategories: categories.length,
                      totalGroups: categoryGroups.length,
                      totalRecipes: totalRecipes,
                    ),
                  ),
                ),

                // Category groups
                ...categoryGroups.entries.map((entry) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      child: _CategoryGroup(
                        type: entry.key,
                        categories: entry.value,
                        provider: provider,
                        context: context,
                      ),
                    ),
                  );
                }),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: Color(0xFF1A1A2E)),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  'Browse recipes by category',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsBanner extends StatelessWidget {
  final int totalCategories;
  final int totalGroups;
  final int totalRecipes;

  const _StatsBanner({
    required this.totalCategories,
    required this.totalGroups,
    required this.totalRecipes,
  });

  static const Color _accent = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.35),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _StatItem(icon: Icons.label_rounded, value: '$totalCategories', label: 'Categories'),
          _VertDivider(),
          _StatItem(icon: Icons.folder_rounded, value: '$totalGroups', label: 'Groups'),
          _VertDivider(),
          _StatItem(icon: Icons.menu_book_rounded, value: '$totalRecipes', label: 'Recipes'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 20),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.75), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: Colors.white.withOpacity(0.25));
  }
}

class _CategoryGroup extends StatelessWidget {
  final String type;
  final List categories;
  final RecipeProvider provider;
  final BuildContext context;

  const _CategoryGroup({
    required this.type,
    required this.categories,
    required this.provider,
    required this.context,
  });

  @override
  Widget build(BuildContext buildContext) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _formatCategoryType(type),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${categories.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFF6B35),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Category tiles
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.4,
          ),
          itemCount: categories.length,
          itemBuilder: (ctx, index) {
            final category = categories[index];
            final recipeCount =
                provider.getRecipesByCategory(category.id).length;
            return _CategoryTile(
              category: category,
              recipeCount: recipeCount,
              onTap: () {
                provider.setSelectedCategories([category.id]);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RecipeListScreen()),
                );
              },
            );
          },
        ),
      ],
    );
  }

  String _formatCategoryType(String type) {
    switch (type) {
      case 'meal_type': return 'Meal Types';
      case 'cuisine': return 'Cuisines';
      case 'dietary': return 'Dietary Preferences';
      case 'method': return 'Cooking Methods';
      case 'difficulty': return 'Difficulty Levels';
      case 'time': return 'Preparation Time';
      case 'occasion': return 'Occasions';
      default: return type;
    }
  }
}

class _CategoryTile extends StatefulWidget {
  final dynamic category;
  final int recipeCount;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.recipeCount,
    required this.onTap,
  });

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.category.colorValue as Color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.14),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Icon badge
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      widget.category.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Name + count
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${widget.recipeCount} ${widget.recipeCount == 1 ? 'recipe' : 'recipes'}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),

                // Arrow
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_forward_ios_rounded,
                      size: 10, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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