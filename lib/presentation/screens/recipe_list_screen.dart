// lib/presentation/screens/recipe_list_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/data/models/recipe.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/presentation/widgets/recipe_card.dart';
import 'package:kitchen_whirl/utils/helpers.dart';
import 'package:kitchen_whirl/presentation/providers/shopping_list_provider.dart';
import 'recipe_detail_screen.dart';
import 'add_edit_recipe_screen.dart';
import 'shopping_list_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen>
    with SingleTickerProviderStateMixin {
  bool _isGridView = true;
  bool _isSelectionMode = false;
  final Set<String> _selectedRecipeIds = {};
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _selectionBarController;
  late Animation<double> _selectionBarAnimation;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _selectionBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _selectionBarAnimation = CurvedAnimation(
      parent: _selectionBarController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _selectionBarController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    Provider.of<RecipeProvider>(context, listen: false)
        .setSearchQuery(_searchController.text);
    setState(() {});
  }

  void _enterSelectionMode() {
    setState(() => _isSelectionMode = true);
    _selectionBarController.forward();
  }

  void _exitSelectionMode() {
    _selectionBarController.reverse().then((_) {
      setState(() {
        _isSelectionMode = false;
        _selectedRecipeIds.clear();
      });
    });
  }

  void _toggleRecipe(String id) {
    setState(() {
      if (_selectedRecipeIds.contains(id)) {
        _selectedRecipeIds.remove(id);
      } else {
        _selectedRecipeIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = Provider.of<RecipeProvider>(context);
    final filteredRecipes = recipeProvider.getFilteredRecipes();
    final activeFilters = recipeProvider.selectedCategoryIds.isNotEmpty ||
        recipeProvider.selectedDifficulty != null ||
        recipeProvider.selectedEquipment.isNotEmpty ||
        recipeProvider.maxTime != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Column(
        children: [
          // Custom header
          _buildHeader(context, recipeProvider, activeFilters),

          // Active filter chips
          if (activeFilters) _buildFilterChips(recipeProvider),

          // Count + view toggle bar
          _buildCountBar(filteredRecipes, recipeProvider, activeFilters),

          // Main content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => recipeProvider.refresh(),
              color: Theme.of(context).primaryColor,
              child: filteredRecipes.isEmpty
                  ? _buildEmptyState(context, recipeProvider)
                  : _isGridView
                      ? _buildGridView(filteredRecipes, recipeProvider)
                      : _buildListView(filteredRecipes, recipeProvider),
            ),
          ),
        ],
      ),

      // Floating selection action bar
      bottomNavigationBar: _isSelectionMode
          ? _buildSelectionBar(context, recipeProvider)
          : null,
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(
    BuildContext context,
    RecipeProvider recipeProvider,
    bool activeFilters,
  ) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _isSelectionMode
                      ? Row(
                          key: const ValueKey('selection'),
                          children: [
                            GestureDetector(
                              onTap: _exitSelectionMode,
                              child: const Icon(Icons.close_rounded,
                                  color: Color(0xFF1A1A2E)),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedRecipeIds.isEmpty
                                  ? 'Select recipes'
                                  : '${_selectedRecipeIds.length} selected',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A2E),
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          key: ValueKey('normal'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Recipes',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A2E),
                                letterSpacing: -0.8,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              if (!_isSelectionMode) ...[
                _headerAction(
                  icon: Icons.shopping_cart_outlined,
                  tooltip: 'Create Shopping List',
                  onTap: _enterSelectionMode,
                ),
                const SizedBox(width: 8),
                _headerAction(
                  icon: _isGridView
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                  tooltip: 'Toggle view',
                  onTap: () => setState(() => _isGridView = !_isGridView),
                ),
                if (activeFilters) ...[
                  const SizedBox(width: 8),
                  _headerAction(
                    icon: Icons.filter_alt_off_rounded,
                    tooltip: 'Clear filters',
                    onTap: () {
                      recipeProvider.clearFilters();
                      _searchController.clear();
                    },
                    color: Colors.orange,
                  ),
                ],
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Search field
          _buildSearchBar(),
        ],
      ),
    );
  }

  Widget _headerAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (color ?? const Color(0xFF1A1A2E)).withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon,
            size: 20, color: color ?? const Color(0xFF1A1A2E)),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search recipes…',
          hintStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 15),
          prefixIcon: const Icon(Icons.search_rounded,
              color: Color(0xFFBDBDBD), size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () => _searchController.clear(),
                  child: const Icon(Icons.close_rounded,
                      color: Color(0xFFBDBDBD), size: 18),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────────────────

  Widget _buildFilterChips(RecipeProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: SizedBox(
        height: 36,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            if (provider.selectedCategoryIds.isNotEmpty)
              ...provider.selectedCategoryIds.map((catId) {
                final category = provider.categories
                    .firstWhere((cat) => cat.id == catId);
                return _filterChip(
                  label: '${category.icon}  ${category.name}',
                  color: category.colorValue.value,
                  onDelete: () {
                    provider.setSelectedCategories(
                      provider.selectedCategoryIds
                          .where((id) => id != catId)
                          .toList(),
                    );
                  },
                );
              }),
            if (provider.selectedDifficulty != null)
              _filterChip(
                label: '⚡  ${provider.selectedDifficulty}',
                color: Colors.orange.value,
                onDelete: () => provider.setSelectedDifficulty(null),
              ),
            if (provider.maxTime != null)
              _filterChip(
                label: '⏱  ${provider.maxTime} min max',
                color: Colors.blue.value,
                onDelete: () => provider.setMaxTime(null),
              ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required int color,
    required VoidCallback onDelete,
  }) {
    final c = Color(color);
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onDelete,
            child: Icon(Icons.close_rounded, size: 14, color: c),
          ),
        ],
      ),
    );
  }

  // ── Count Bar ─────────────────────────────────────────────────────────────

  Widget _buildCountBar(
    List<Recipe> recipes,
    RecipeProvider provider,
    bool activeFilters,
  ) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Text(
            '${recipes.length} ${recipes.length == 1 ? 'recipe' : 'recipes'}',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF9E9E9E),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (activeFilters) ...[
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'filtered',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.orange,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context, RecipeProvider provider) {
    final hasSearch = _searchController.text.isNotEmpty;
    final hasFilters = provider.selectedCategoryIds.isNotEmpty ||
        provider.selectedDifficulty != null ||
        provider.maxTime != null;

    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
        Center(
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasSearch || hasFilters
                      ? Icons.search_off_rounded
                      : Icons.restaurant_menu_rounded,
                  size: 40,
                  color: Colors.grey[400],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hasSearch || hasFilters
                    ? 'No matching recipes'
                    : 'No recipes yet',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasSearch || hasFilters
                    ? 'Try different keywords or clear your filters'
                    : 'Add your first recipe to get started',
                style: const TextStyle(
                    fontSize: 14, color: Color(0xFF9E9E9E)),
                textAlign: TextAlign.center,
              ),
              if (hasSearch || hasFilters) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    provider.clearFilters();
                    _searchController.clear();
                  },
                  icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                  label: const Text('Clear Filters'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Grid View ─────────────────────────────────────────────────────────────

  Widget _buildGridView(List<Recipe> recipes, RecipeProvider provider) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        final isSelected = _selectedRecipeIds.contains(recipe.id);

        return GestureDetector(
          onLongPress: () {
            if (!_isSelectionMode) {
              _enterSelectionMode();
              _toggleRecipe(recipe.id);
            }
          },
          onTap: _isSelectionMode
              ? () => _toggleRecipe(recipe.id)
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RecipeDetailScreen(recipeId: recipe.id),
                    ),
                  ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: Stack(
              children: [
                RecipeCard(
                  recipe: recipe,
                  isSelected:
                      _isSelectionMode ? isSelected : null,
                  onSelectionChanged: () => _toggleRecipe(recipe.id),
                  onTap: _isSelectionMode
                      ? () => _toggleRecipe(recipe.id)
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RecipeDetailScreen(recipeId: recipe.id),
                            ),
                          ),
                  onDelete: () =>
                      _confirmDeleteRecipe(context, recipe),
                ),
                if (_isSelectionMode)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.grey.shade400,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 14)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── List View ─────────────────────────────────────────────────────────────

  Widget _buildListView(List<Recipe> recipes, RecipeProvider provider) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        final isSelected = _selectedRecipeIds.contains(recipe.id);

        return GestureDetector(
          onLongPress: () {
            if (!_isSelectionMode) {
              _enterSelectionMode();
              _toggleRecipe(recipe.id);
            }
          },
          onTap: _isSelectionMode
              ? () => _toggleRecipe(recipe.id)
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RecipeDetailScreen(recipeId: recipe.id),
                    ),
                  ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).primaryColor.withOpacity(0.04)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).primaryColor.withOpacity(0.4)
                    : Colors.transparent,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Selection indicator or image
                  if (_isSelectionMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 14)
                            : null,
                      ),
                    ),

                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: recipe.imagePaths.isNotEmpty
                        ? Image.file(
                            File(recipe.imagePaths.first),
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.restaurant_menu_rounded,
                                size: 28, color: Colors.grey[400]),
                          ),
                  ),
                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF1A1A2E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            _infoChip(
                              Icons.timer_rounded,
                              AppHelpers.formatTime(recipe.totalTime),
                              Colors.blue,
                            ),
                            const SizedBox(width: 6),
                            _infoChip(
                              Icons.speed_rounded,
                              recipe.difficulty.capitalize(),
                              Colors.purple,
                            ),
                          ],
                        ),
                        if (recipe.categoryIds.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: 4,
                              children:
                                  recipe.categoryIds.take(2).map((catId) {
                                final category = provider.categories
                                    .firstWhere((cat) => cat.id == catId);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: category.colorValue
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${category.icon} ${category.name}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: category.colorValue,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Actions
                  if (!_isSelectionMode)
                    _buildListItemMenu(context, recipe),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildListItemMenu(BuildContext context, Recipe recipe) {
    return GestureDetector(
      onTap: () => _showItemMenu(context, recipe),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.more_vert_rounded,
            size: 18, color: Color(0xFF9E9E9E)),
      ),
    );
  }

  void _showItemMenu(BuildContext context, Recipe recipe) {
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
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text(
              recipe.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            _menuOption(
              icon: Icons.edit_rounded,
              iconColor: Colors.blue,
              label: 'Edit Recipe',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddEditRecipeScreen(recipeToEdit: recipe),
                  ),
                );
              },
            ),
            const Divider(height: 8),
            _menuOption(
              icon: Icons.delete_outline_rounded,
              iconColor: Colors.red,
              label: 'Delete Recipe',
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

  Widget _menuOption({
    required IconData icon,
    required Color iconColor,
    required String label,
    Color? labelColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: labelColor ?? const Color(0xFF1A1A2E),
        ),
      ),
    );
  }

  // ── Selection Bar ─────────────────────────────────────────────────────────

  Widget _buildSelectionBar(BuildContext context, RecipeProvider provider) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(_selectionBarAnimation),
      child: Container(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedRecipeIds.isEmpty
                        ? 'Tap recipes to select'
                        : '${_selectedRecipeIds.length} recipe${_selectedRecipeIds.length == 1 ? '' : 's'} selected',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  if (_selectedRecipeIds.isNotEmpty)
                    const Text(
                      'Create a combined shopping list',
                      style: TextStyle(
                          fontSize: 12, color: Color(0xFF9E9E9E)),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _selectedRecipeIds.isEmpty
                  ? null
                  : () {
                      final selectedRecipes = provider.recipes
                          .where((r) =>
                              _selectedRecipeIds.contains(r.id))
                          .toList();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ShoppingListScreen(
                            selectedRecipes: selectedRecipes,
                          ),
                        ),
                      ).then((_) => _exitSelectionMode());
                    },
              icon: const Icon(Icons.shopping_cart_rounded, size: 18),
              label: const Text('Shop',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<void> _confirmDeleteRecipe(
      BuildContext context, Recipe recipe) async {
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      'Delete Recipe',
      'Are you sure you want to delete "${recipe.title}"?',
    );

    if (confirmed) {
      await Provider.of<RecipeProvider>(context, listen: false)
          .deleteRecipe(recipe.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Text('"${recipe.title}" deleted',
                        style: const TextStyle(
                            fontWeight: FontWeight.w500))),
              ],
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}