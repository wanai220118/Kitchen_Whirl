// lib/presentation/screens/recipe_detail_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/data/models/recipe.dart';
import 'package:kitchen_whirl/data/models/attempt.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/presentation/providers/auth_provider.dart';
import 'package:kitchen_whirl/presentation/providers/favorites_provider.dart';
import 'package:kitchen_whirl/utils/helpers.dart';
import 'package:kitchen_whirl/presentation/widgets/attempt_card.dart';
import 'add_edit_recipe_screen.dart';
import 'attempts_screen.dart';
import 'cook_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with TickerProviderStateMixin {
  late Recipe? _recipe;
  late List<Attempt> _attempts;
  int _currentTab = 0;
  int _scaledServings = 1;

  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Checked ingredients tracking
  final Set<int> _checkedIngredients = {};
  // Checked instructions tracking
  final Set<int> _completedSteps = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() => _currentTab = _tabController.index);
    });
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
    _loadRecipe();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _loadRecipe() {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    _recipe = provider.getRecipe(widget.recipeId);
    _attempts = provider.getAttemptsForRecipe(widget.recipeId);
    if (_recipe != null) {
      _scaledServings = _recipe!.servings;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_recipe == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F8FC),
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text('Recipe not found',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF9E9E9E))),
            ],
          ),
        ),
      );
    }

    final recipe = _recipe!;
    final provider = Provider.of<RecipeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final categories = provider.categories
        .where((cat) => recipe.categoryIds.contains(cat.id))
        .toList();
    final isAdmin = authProvider.isAdmin;
    final isFavorite = favoritesProvider.isFavorite(recipe.id);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildSliverAppBar(
              context, recipe, isFavorite, isAdmin, favoritesProvider, provider),
        ],
        body: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRecipeTab(context, recipe, categories, provider),
                    _buildGalleryTab(recipe),
                    _buildAttemptsTab(recipe),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _currentTab == 2
          ? _buildAddAttemptFAB(recipe)
          : _currentTab == 0
              ? _buildCookModeFAB(recipe)
              : null,
    );
  }

  // ── App Bar ───────────────────────────────────────────────────────────────

  Widget _buildSliverAppBar(
    BuildContext context,
    Recipe recipe,
    bool isFavorite,
    bool isAdmin,
    FavoritesProvider favoritesProvider,
    RecipeProvider provider,
  ) {
    return SliverAppBar(
      expandedHeight: recipe.imagePaths.isNotEmpty ? 300 : 120,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black12,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: _circleButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: _circleButton(
            icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            iconColor: isFavorite ? Colors.red : null,
            onTap: () async {
              await favoritesProvider.toggleFavorite(recipe.id);
              setState(() {});
            },
          ),
        ),
        if (isAdmin) ...[
          Padding(
            padding: const EdgeInsets.all(8),
            child: _circleButton(
              icon: Icons.edit_rounded,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddEditRecipeScreen(recipeToEdit: recipe),
                  ),
                ).then((_) => setState(() => _loadRecipe()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            child: _circleButton(
              icon: Icons.more_vert_rounded,
              onTap: () => _showMoreMenu(context, provider, recipe),
            ),
          ),
        ],
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            recipe.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
        background: recipe.imagePaths.isNotEmpty
            ? Hero(
                tag: recipe.id,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(recipe.imagePaths.first),
                      fit: BoxFit.cover,
                    ),
                    // Gradient overlay
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade300, Colors.deepOrange.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.restaurant_menu_rounded,
                    size: 64, color: Colors.white54),
              ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: iconColor ?? const Color(0xFF1A1A2E)),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: Theme.of(context).primaryColor,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: Theme.of(context).primaryColor,
        unselectedLabelColor: const Color(0xFF9E9E9E),
        labelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.menu_book_rounded, size: 16),
                SizedBox(width: 6),
                Text('Recipe'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.photo_library_rounded, size: 16),
                SizedBox(width: 6),
                Text('Gallery'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.history_rounded, size: 16),
                const SizedBox(width: 6),
                const Text('Attempts'),
                if (_attempts.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_attempts.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Recipe Tab ─────────────────────────────────────────────────────────────

  Widget _buildRecipeTab(BuildContext context, Recipe recipe, List categories,
      RecipeProvider provider) {
    final scaledIngredients = _scaledServings == recipe.servings
        ? recipe.ingredients
        : provider.scaleIngredients(
            recipe.ingredients, recipe.servings, _scaledServings);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick stats card
          _buildQuickStats(recipe),
          const SizedBox(height: 20),

          // Description
          if (recipe.description.isNotEmpty) ...[
            _buildSectionHeader('Description', Icons.notes_rounded),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _softShadow,
              ),
              child: Text(
                recipe.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF444444),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Categories
          if (categories.isNotEmpty) ...[
            _buildSectionHeader('Categories', Icons.label_rounded),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: category.colorValue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: category.colorValue.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${category.icon}  ${category.name}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: category.colorValue,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Equipment
          if (recipe.equipment.isNotEmpty) ...[
            _buildSectionHeader('Equipment', Icons.kitchen_rounded),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recipe.equipment.map((eq) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    _formatEquipment(eq),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue.shade700),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Ingredients
          _buildIngredientsSection(context, recipe, scaledIngredients),
          const SizedBox(height: 24),

          // Instructions
          _buildInstructionsSection(recipe),
          const SizedBox(height: 24),

          // Chef's Notes
          if (recipe.notes.isNotEmpty) ...[
            _buildSectionHeader("Chef's Notes", Icons.lightbulb_rounded),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.amber.shade50,
                    Colors.orange.shade50,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote_rounded,
                      color: Colors.amber.shade600, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      recipe.notes,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Colors.brown.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Last updated
          Center(
            child: Text(
              'Last updated ${DateFormat('MMM dd, yyyy').format(recipe.updatedAt)}',
              style: const TextStyle(
                  color: Color(0xFFBDBDBD),
                  fontSize: 12,
                  fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Recipe recipe) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _softShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.timer_rounded, 'Prep',
              '${recipe.prepTime}m', Colors.blue),
          _buildDivider(),
          _buildStatItem(Icons.local_fire_department_rounded, 'Cook',
              '${recipe.cookTime}m', Colors.orange),
          _buildDivider(),
          _buildStatItem(Icons.people_rounded, 'Serves',
              '${recipe.servings}', Colors.green),
          _buildDivider(),
          _buildStatItem(Icons.speed_rounded, 'Level',
              recipe.difficulty.capitalize(), Colors.purple),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
        height: 36, width: 1, color: const Color(0xFFF0F0F0));
  }

  Widget _buildStatItem(
      IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Color(0xFF1A1A2E),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF9E9E9E),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientsSection(
    BuildContext context,
    Recipe recipe,
    List<dynamic> scaledIngredients,
  ) {
    final isScaled = _scaledServings != recipe.servings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildSectionHeader('Ingredients', Icons.shopping_cart),
            const Spacer(),
            _buildServingsControl(recipe),
          ],
        ),
        if (isScaled)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Scaled ${(_scaledServings / recipe.servings).toStringAsFixed(1)}× from ${recipe.servings} servings',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).primaryColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _softShadow,
          ),
          child: Column(
            children: scaledIngredients.asMap().entries.map((entry) {
              final isChecked = _checkedIngredients.contains(entry.key);
              final isLast = entry.key == scaledIngredients.length - 1;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isChecked) {
                      _checkedIngredients.remove(entry.key);
                    } else {
                      _checkedIngredients.add(entry.key);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: isChecked
                        ? Colors.green.withOpacity(0.05)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: !isLast
                        ? Border(
                            bottom: BorderSide(
                                color: const Color(0xFFF0F0F0)))
                        : null,
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isChecked
                              ? Colors.green
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isChecked
                                ? Colors.green
                                : const Color(0xFFDDDDDD),
                            width: 1.5,
                          ),
                        ),
                        child: isChecked
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: isChecked
                                ? const Color(0xFF9E9E9E)
                                : const Color(0xFF1A1A2E),
                            decoration: isChecked
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildServingsControl(Recipe recipe) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _servingsButton(
            icon: Icons.remove_rounded,
            onTap: _scaledServings > 1
                ? () => setState(() => _scaledServings--)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$_scaledServings',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ),
          _servingsButton(
            icon: Icons.add_rounded,
            onTap: () => setState(() => _scaledServings++),
          ),
          if (_scaledServings != recipe.servings)
            GestureDetector(
              onTap: () => setState(() {
                _scaledServings = recipe.servings;
              }),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _servingsButton(
      {required IconData icon, required VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? const Color(0xFF1A1A2E) : const Color(0xFFDDDDDD),
        ),
      ),
    );
  }

  Widget _buildInstructionsSection(Recipe recipe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Instructions', Icons.list_alt_rounded),
        const SizedBox(height: 12),
        ...recipe.instructions.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isCompleted = _completedSteps.contains(index);

          return GestureDetector(
            onTap: () {
              setState(() {
                if (isCompleted) {
                  _completedSteps.remove(index);
                } else {
                  _completedSteps.add(index);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green.withOpacity(0.06)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.3)
                      : const Color(0xFFF0F0F0),
                ),
                boxShadow: isCompleted ? [] : _softShadow,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green
                          : Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 16)
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      step,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: isCompleted
                            ? const Color(0xFF9E9E9E)
                            : const Color(0xFF333333),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  // ── Gallery Tab ───────────────────────────────────────────────────────────

  Widget _buildGalleryTab(Recipe recipe) {
    final images = recipe.imagePaths;

    return images.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.photo_library_outlined,
                      size: 36, color: Colors.grey[400]),
                ),
                const SizedBox(height: 16),
                const Text('No photos yet',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9E9E9E))),
                const SizedBox(height: 6),
                const Text('Add images when editing this recipe',
                    style: TextStyle(fontSize: 13, color: Color(0xFFBDBDBD))),
              ],
            ),
          )
        : GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: images.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _showImageViewer(context, images, index),
                child: Hero(
                  tag: 'gallery_$index',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(images[index]), fit: BoxFit.cover),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${index + 1}/${images.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
  }

  // ── Attempts Tab ──────────────────────────────────────────────────────────

  Widget _buildAttemptsTab(Recipe recipe) {
    return _attempts.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.history_outlined,
                      size: 36, color: Colors.grey[400]),
                ),
                const SizedBox(height: 16),
                const Text('No attempts recorded',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9E9E9E))),
                const SizedBox(height: 6),
                const Text('Tap + to log your first cooking attempt',
                    style: TextStyle(fontSize: 13, color: Color(0xFFBDBDBD))),
              ],
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: _attempts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return AttemptCard(
                attempt: _attempts[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AttemptsScreen(
                        recipeId: recipe.id,
                        attemptToEdit: _attempts[index],
                        onAttemptAdded: () =>
                            setState(() => _loadRecipe()),
                      ),
                    ),
                  );
                },
              );
            },
          );
  }

  // ── FABs ──────────────────────────────────────────────────────────────────

  Widget _buildCookModeFAB(Recipe recipe) {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CookModeScreen(recipeId: recipe.id)),
        );
      },
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Cook Mode',
          style: TextStyle(fontWeight: FontWeight.w600)),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _buildAddAttemptFAB(Recipe recipe) {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AttemptsScreen(
              recipeId: recipe.id,
              onAttemptAdded: () => setState(() => _loadRecipe()),
            ),
          ),
        );
      },
      icon: const Icon(Icons.add_rounded),
      label: const Text('Log Attempt',
          style: TextStyle(fontWeight: FontWeight.w600)),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  // ── Dialogs & Menus ───────────────────────────────────────────────────────

  void _showMoreMenu(
      BuildContext context, RecipeProvider provider, Recipe recipe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            _buildMenuOption(
              icon: Icons.copy_rounded,
              iconColor: Colors.blue,
              label: 'Duplicate Recipe',
              subtitle: 'Create a copy of this recipe',
              onTap: () {
                Navigator.pop(context);
                _duplicateRecipe(context, provider, recipe);
              },
            ),
            const Divider(height: 16),
            _buildMenuOption(
              icon: Icons.delete_outline_rounded,
              iconColor: Colors.red,
              label: 'Delete Recipe',
              subtitle: 'This will also delete all attempts',
              labelColor: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteRecipe(context, recipe);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String subtitle,
    Color? labelColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: labelColor ?? const Color(0xFF1A1A2E),
        ),
      ),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
    );
  }

  void _showImageViewer(
      BuildContext context, List<String> images, int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: PageView.builder(
                itemCount: images.length,
                controller: PageController(initialPage: index),
                itemBuilder: (context, pageIndex) {
                  return Hero(
                    tag: 'gallery_$pageIndex',
                    child: InteractiveViewer(
                      child: Image.file(
                        File(images[pageIndex]),
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 48,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${index + 1} / ${images.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _duplicateRecipe(
    BuildContext context,
    RecipeProvider provider,
    Recipe recipe,
  ) async {
    try {
      await provider.duplicateRecipe(recipe);
      if (context.mounted) _showSnackBar(context, 'Recipe duplicated!');
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Error duplicating recipe: $e',
            isError: true);
      }
    }
  }

  Future<void> _confirmDeleteRecipe(
      BuildContext context, Recipe recipe) async {
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      'Delete Recipe',
      'Are you sure you want to delete "${recipe.title}"? This will also delete all associated attempts.',
    );

    if (confirmed) {
      await Provider.of<RecipeProvider>(context, listen: false)
          .deleteRecipe(recipe.id);
      Navigator.pop(context);
      _showSnackBar(context, '"${recipe.title}" deleted');
    }
  }

  void _showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(message,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
          ],
        ),
        backgroundColor:
            isError ? Colors.red.shade700 : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<BoxShadow> get _softShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ];

  String _formatEquipment(String equipment) {
    switch (equipment) {
      case 'refrigerator':
        return '🧊 Refrigerator';
      case 'stovetop':
        return '🔥 Stovetop';
      case 'microwave':
        return '📱 Microwave';
      case 'oven':
        return '🔥 Oven';
      case 'blender':
        return '⚡ Blender';
      case 'mixer':
        return '🌀 Mixer';
      case 'no-cook':
        return '🥗 No Cooking';
      default:
        return equipment;
    }
  }
}