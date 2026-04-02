// lib/presentation/screens/shopping_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/shopping_list_provider.dart';
import '../providers/recipe_provider.dart';
import '../../data/models/shopping_list.dart';
import '../../data/models/recipe.dart';

class ShoppingListScreen extends StatelessWidget {
  final ShoppingList? shoppingList;
  final List<Recipe>? selectedRecipes;

  const ShoppingListScreen({
    super.key,
    this.shoppingList,
    this.selectedRecipes,
  });

  @override
  Widget build(BuildContext context) {
    final shoppingListProvider = Provider.of<ShoppingListProvider>(context);

    if (shoppingList != null) {
      return _ShoppingListDetail(
          provider: shoppingListProvider, list: shoppingList!);
    }

    if (selectedRecipes != null && selectedRecipes!.isNotEmpty) {
      return _CreateShoppingList(
          provider: shoppingListProvider, recipes: selectedRecipes!);
    }

    return _ShoppingListsHome(provider: shoppingListProvider);
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

List<BoxShadow> get _softShadow => [
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ];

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

Future<void> confirmDelete(
  BuildContext context,
  ShoppingListProvider provider,
  ShoppingList list,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: Colors.red, size: 28),
          ),
          const SizedBox(height: 16),
          const Text(
            'Delete List?',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E)),
          ),
        ],
      ),
      content: Text(
        'Are you sure you want to delete "${list.name}"? This cannot be undone.',
        textAlign: TextAlign.center,
        style:
            const TextStyle(color: Color(0xFF666666), height: 1.5),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    await provider.deleteShoppingList(list.id);
    if (context.mounted) Navigator.pop(context);
  }
}

// ── Shopping Lists Home ───────────────────────────────────────────────────────

class _ShoppingListsHome extends StatelessWidget {
  final ShoppingListProvider provider;

  const _ShoppingListsHome({required this.provider});

  @override
  Widget build(BuildContext context) {
    final lists = provider.shoppingLists;
    final completed = lists.where((l) => l.isCompleted).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Column(
        children: [
          _buildHeader(context, lists, completed),
          Expanded(
            child: lists.isEmpty
                ? _buildEmptyState(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: lists.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _buildListCard(context, lists[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, List<ShoppingList> lists, int completed) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: const Color(0xFF1A1A2E),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Shopping Lists',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ],
          ),
          if (lists.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                _statChip('${lists.length}', 'Total',
                    Icons.list_alt_rounded, Colors.blue),
                const SizedBox(width: 10),
                _statChip('$completed', 'Done',
                    Icons.check_circle_rounded, Colors.green),
                const SizedBox(width: 10),
                _statChip('${lists.length - completed}', 'Active',
                    Icons.shopping_cart_rounded, Colors.orange),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statChip(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF9E9E9E),
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context, ShoppingList list) {
    final checkedCount =
        list.ingredients.where((i) => i.startsWith('✓')).length;
    final total = list.ingredients.length;
    final progress = total > 0 ? checkedCount / total : 0.0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ShoppingListScreen(shoppingList: list),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _softShadow,
        ),
        child: Row(
          children: [
            // Status icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: list.isCompleted
                    ? Colors.green.withOpacity(0.12)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                list.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.shopping_cart_rounded,
                color: list.isCompleted ? Colors.green : Colors.blue,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    list.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF1A1A2E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${list.ingredients.length} items · ${list.recipeIds.length} ${list.recipeIds.length == 1 ? 'recipe' : 'recipes'}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9E9E9E)),
                  ),
                  if (total > 0) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.shade100,
                        color: list.isCompleted
                            ? Colors.green
                            : Colors.blue,
                        minHeight: 4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () =>
                  confirmDelete(context, provider, list),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: Colors.red, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_cart_outlined,
                size: 40, color: Colors.grey[400]),
          ),
          const SizedBox(height: 20),
          const Text(
            'No shopping lists yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select recipes from your list\nto create a shopping list',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E), height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ── Create Shopping List ──────────────────────────────────────────────────────

class _CreateShoppingList extends StatefulWidget {
  final ShoppingListProvider provider;
  final List<Recipe> recipes;

  const _CreateShoppingList(
      {required this.provider, required this.recipes});

  @override
  State<_CreateShoppingList> createState() => _CreateShoppingListState();
}

class _CreateShoppingListState extends State<_CreateShoppingList> {
  late TextEditingController _nameController;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text:
          'Shopping List · ${DateFormat('MMM dd').format(DateTime.now())}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalIngredients =
        widget.recipes.fold(0, (a, b) => a + b.ingredients.length);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: const Color(0xFF1A1A2E),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Shopping List',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFF0F0F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name field
            _sectionLabel('List Name'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'e.g. Weekly Groceries',
                hintStyle:
                    const TextStyle(color: Color(0xFFBDBDBD)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFFE8E8E8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFFE8E8E8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      BorderSide(color: Theme.of(context).primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 28),

            // Summary stats
            Row(
              children: [
                _miniStat('${widget.recipes.length}',
                    'Recipes', Icons.restaurant_menu_rounded, Colors.blue),
                const SizedBox(width: 10),
                _miniStat('$totalIngredients',
                    'Ingredients', Icons.shopping_cart, Colors.green),
              ],
            ),
            const SizedBox(height: 24),

            // Recipe list
            _sectionLabel(
                'Included Recipes (${widget.recipes.length})'),
            const SizedBox(height: 10),
            ...widget.recipes.map((recipe) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: Colors.orange,
                            size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            Text(
                              '${recipe.ingredients.length} ingredients',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9E9E9E)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isCreating ? null : _create,
        icon: _isCreating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.check_rounded),
        label: Text(
          _isCreating ? 'Creating…' : 'Create List',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Future<void> _create() async {
    setState(() => _isCreating = true);
    try {
      final list = await widget.provider.createShoppingListFromRecipes(
        name: _nameController.text.trim().isEmpty
            ? 'Shopping List · ${DateFormat('MMM dd').format(DateTime.now())}'
            : _nameController.text.trim(),
        recipes: widget.recipes,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ShoppingListScreen(shoppingList: list),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF555555),
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _miniStat(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9E9E),
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shopping List Detail ──────────────────────────────────────────────────────

class _ShoppingListDetail extends StatefulWidget {
  final ShoppingListProvider provider;
  final ShoppingList list;

  const _ShoppingListDetail(
      {required this.provider, required this.list});

  @override
  State<_ShoppingListDetail> createState() =>
      _ShoppingListDetailState();
}

class _ShoppingListDetailState extends State<_ShoppingListDetail> {
  late Set<int> _checked;

  @override
  void initState() {
    super.initState();
    _checked = {};
  }

  int get _checkedCount => _checked.length;
  int get _totalCount => widget.list.ingredients.length;
  double get _progress =>
      _totalCount > 0 ? _checkedCount / _totalCount : 0.0;

  @override
  Widget build(BuildContext context) {
    final recipeProvider = Provider.of<RecipeProvider>(context);
    final recipes = widget.list.recipeIds
        .map((id) => recipeProvider.getRecipe(id))
        .whereType<Recipe>()
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Column(
        children: [
          _buildHeader(context, recipes),
          _buildProgressBar(),
          Expanded(
            child: widget.list.ingredients.isEmpty
                ? _buildEmptyIngredients(context)
                : ListView.separated(
                    padding:
                        const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: widget.list.ingredients.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _buildIngredientTile(context, index),
                  ),
          ),
        ],
      ),
      floatingActionButton: _checkedCount > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                setState(() => _checked.clear());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reset',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              backgroundColor: Colors.blueGrey,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, List<Recipe> recipes) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20, color: Color(0xFF1A1A2E)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.list.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => confirmDelete(
                    context, widget.provider, widget.list),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red, size: 20),
                ),
              ),
            ],
          ),
          if (recipes.isNotEmpty) ...[
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: recipes.map((recipe) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.orange.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.restaurant_menu_rounded,
                            size: 12, color: Colors.orange),
                        const SizedBox(width: 6),
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final allDone = _checkedCount == _totalCount && _totalCount > 0;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_checkedCount / $_totalCount items',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9E9E9E),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: allDone
                    ? const Row(
                        key: ValueKey('done'),
                        children: [
                          Icon(Icons.celebration_rounded,
                              size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text(
                            'All done!',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        key: const ValueKey('pct'),
                        '${(_progress * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.blue,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.grey.shade100,
                color: allDone ? Colors.green : Colors.blue,
                minHeight: 6,
              ),
            ),
          ),
          const Divider(height: 16, color: Color(0xFFF0F0F0)),
        ],
      ),
    );
  }

  Widget _buildIngredientTile(BuildContext context, int index) {
    final ingredient = widget.list.ingredients[index];
    final isChecked = _checked.contains(index);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isChecked) {
            _checked.remove(index);
          } else {
            _checked.add(index);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isChecked
              ? Colors.green.withOpacity(0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isChecked
                ? Colors.green.withOpacity(0.25)
                : Colors.transparent,
          ),
          boxShadow: isChecked ? [] : _softShadow,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isChecked ? Colors.green : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: isChecked
                      ? Colors.green
                      : const Color(0xFFDDDDDD),
                  width: 1.5,
                ),
              ),
              child: isChecked
                  ? const Icon(Icons.check_rounded,
                      size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                ingredient,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: isChecked
                      ? const Color(0xFF9E9E9E)
                      : const Color(0xFF1A1A2E),
                  decoration: isChecked
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: const Color(0xFF9E9E9E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyIngredients(BuildContext context) {
    return Center(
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
            child: Icon(Icons.shopping_cart,
                size: 36, color: Colors.grey[400]),
          ),
          const SizedBox(height: 16),
          const Text(
            'No ingredients',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9E9E9E),
            ),
          ),
        ],
      ),
    );
  }
}