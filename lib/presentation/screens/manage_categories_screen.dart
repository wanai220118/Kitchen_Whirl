// lib/presentation/screens/manage_categories_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../../data/models/category.dart';
import '../../utils/helpers.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  final Map<String, Color> _categoryTypeColors = {
    'meal_type': Colors.blue,
    'cuisine': Colors.orange,
    'dietary': Colors.green,
    'method': Colors.purple,
    'difficulty': Colors.red,
    'time': Colors.teal,
    'occasion': Colors.pink,
  };

  final Map<String, IconData> _categoryTypeIcons = {
    'meal_type': Icons.restaurant_menu,
    'cuisine': Icons.public,
    'dietary': Icons.eco,
    'method': Icons.whatshot,
    'difficulty': Icons.bar_chart,
    'time': Icons.timer,
    'occasion': Icons.celebration,
  };

  final List<String> _categoryTypes = [
    'meal_type',
    'cuisine',
    'dietary',
    'method',
    'difficulty',
    'time',
    'occasion',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final categories = categoryProvider.categories;

    final categoryGroups = <String, List<Category>>{};
    for (var category in categories) {
      categoryGroups.putIfAbsent(category.type, () => []);
      categoryGroups[category.type]!.add(category);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: _buildAppBar(context, categoryProvider),
      body: categories.isEmpty
          ? _buildEmptyState(context, categoryProvider)
          : _buildCategoryList(context, categoryProvider, categoryGroups),
      floatingActionButton: _buildFAB(context, categoryProvider),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, CategoryProvider provider) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black12,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
              letterSpacing: -0.5,
            ),
          ),
          Consumer<CategoryProvider>(
            builder: (context, p, _) => Text(
              '${p.categories.length} categories',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9E9E9E),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: const Color(0xFF1A1A2E),
        onPressed: () => Navigator.pop(context),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFF0F0F0)),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, CategoryProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.category_outlined,
              size: 48,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No categories yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add categories to organise\nyour recipes better',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF9E9E9E),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => _showAddCategoryDialog(context, provider),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add First Category'),
            style: FilledButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    CategoryProvider provider,
    Map<String, List<Category>> categoryGroups,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [
        // Info banner
        _buildInfoBanner(),
        const SizedBox(height: 24),

        // Stats row
        _buildStatsRow(categoryGroups),
        const SizedBox(height: 28),

        // Category groups
        ...categoryGroups.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final groupEntry = entry.value;
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final delay = (index * 0.1).clamp(0.0, 0.6);
              final slideAnimation = Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Interval(delay, (delay + 0.4).clamp(0.0, 1.0),
                    curve: Curves.easeOutCubic),
              ));
              final fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(delay, (delay + 0.4).clamp(0.0, 1.0)),
                ),
              );
              return FadeTransition(
                opacity: fadeAnimation,
                child: SlideTransition(
                  position: slideAnimation,
                  child: _buildCategoryGroup(
                      context, provider, groupEntry.key, groupEntry.value),
                ),
              );
            },
          );
        }).toList(),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100.withOpacity(0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.auto_awesome_rounded,
                color: Colors.blue.shade700, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Categories help organise your recipes. They\'re saved automatically for future use.',
              style: TextStyle(
                color: Colors.blue.shade900,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Map<String, List<Category>> groups) {
    final totalCount = groups.values.fold(0, (a, b) => a + b.length);
    return Row(
      children: [
        _buildStatChip(
            '$totalCount', 'Total', Icons.category_rounded, Colors.blue),
        const SizedBox(width: 10),
        _buildStatChip('${groups.length}', 'Types',
            Icons.account_tree_rounded, Colors.purple),
        const SizedBox(width: 10),
        _buildStatChip(
            groups.values.isNotEmpty
                ? '${(totalCount / groups.length).toStringAsFixed(1)}'
                : '0',
            'Avg/Type',
            Icons.bar_chart_rounded,
            Colors.orange),
      ],
    );
  }

  Widget _buildStatChip(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF9E9E9E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGroup(
    BuildContext context,
    CategoryProvider provider,
    String type,
    List<Category> categories,
  ) {
    final typeColor = _categoryTypeColors[type] ?? Colors.blue;
    final typeIcon = _categoryTypeIcons[type] ?? Icons.label_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Group header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(typeIcon, color: typeColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatCategoryType(type),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      '${categories.length} ${categories.length == 1 ? 'item' : 'items'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
              _buildAddButton(context, provider, type, typeColor),
            ],
          ),
          const SizedBox(height: 12),

          // Category cards
          ...categories.asMap().entries.map((entry) {
            return _buildCategoryCard(
                context, provider, entry.value, typeColor);
          }),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, CategoryProvider provider,
      String type, Color color) {
    return GestureDetector(
      onTap: () => _showAddCategoryDialog(context, provider, initialType: type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              'Add',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    CategoryProvider provider,
    Category category,
    Color typeColor,
  ) {
    final cardColor = category.colorValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: cardColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              category.icon,
              style: const TextStyle(fontSize: 22),
            ),
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Color(0xFF1A1A2E),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _formatCategoryType(category.type),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9E9E9E),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIconAction(
              icon: Icons.edit_rounded,
              color: Colors.blueGrey,
              onTap: () =>
                  _showEditCategoryDialog(context, provider, category),
            ),
            const SizedBox(width: 4),
            _buildIconAction(
              icon: Icons.delete_outline_rounded,
              color: Colors.red,
              onTap: () =>
                  _showDeleteConfirmation(context, provider, category),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconAction({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, CategoryProvider provider) {
    return FloatingActionButton.extended(
      onPressed: () => _showAddCategoryDialog(context, provider),
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'New Category',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────

  void _showAddCategoryDialog(
    BuildContext context,
    CategoryProvider provider, {
    String? initialType,
  }) {
    final nameController = TextEditingController();
    final iconController = TextEditingController();
    String selectedType = initialType ?? _categoryTypes.first;
    Color selectedColor = _categoryTypeColors[selectedType] ?? Colors.blue;
    int selectedColorValue = selectedColor.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => _buildBottomSheet(
          context: context,
          title: 'Add New Category',
          nameController: nameController,
          iconController: iconController,
          selectedType: selectedType,
          selectedColorValue: selectedColorValue,
          onTypeChanged: (value) {
            if (value != null) {
              setState(() {
                selectedType = value;
                selectedColor = _categoryTypeColors[value] ?? Colors.blue;
                selectedColorValue = selectedColor.value;
              });
            }
          },
          onColorChanged: (value) => setState(() => selectedColorValue = value),
          onConfirm: () {
            if (nameController.text.trim().isNotEmpty) {
              final category = Category(
                id: AppHelpers.generateId(),
                name: nameController.text.trim(),
                icon: iconController.text.trim().isEmpty
                    ? '📝'
                    : iconController.text.trim(),
                color: selectedColorValue,
                type: selectedType,
              );
              provider.addCategory(category);
              Navigator.pop(context);
              _showSuccessSnackBar(context, 'Category added successfully!');
            }
          },
          confirmLabel: 'Add Category',
        ),
      ),
    );
  }

  void _showEditCategoryDialog(
    BuildContext context,
    CategoryProvider provider,
    Category category,
  ) {
    final nameController = TextEditingController(text: category.name);
    final iconController = TextEditingController(text: category.icon);
    String selectedType = category.type;
    int selectedColorValue = category.color;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => _buildBottomSheet(
          context: context,
          title: 'Edit Category',
          nameController: nameController,
          iconController: iconController,
          selectedType: selectedType,
          selectedColorValue: selectedColorValue,
          onTypeChanged: (value) {
            if (value != null) {
              setState(() {
                selectedType = value;
                final newColor = _categoryTypeColors[value] ?? Colors.blue;
                selectedColorValue = newColor.value;
              });
            }
          },
          onColorChanged: (value) => setState(() => selectedColorValue = value),
          onConfirm: () {
            if (nameController.text.trim().isNotEmpty) {
              final updatedCategory = Category(
                id: category.id,
                name: nameController.text.trim(),
                icon: iconController.text.trim().isEmpty
                    ? '📝'
                    : iconController.text.trim(),
                color: selectedColorValue,
                type: selectedType,
              );
              provider.updateCategory(updatedCategory);
              Navigator.pop(context);
              _showSuccessSnackBar(context, 'Category updated successfully!');
            }
          },
          confirmLabel: 'Save Changes',
        ),
      ),
    );
  }

  Widget _buildBottomSheet({
    required BuildContext context,
    required String title,
    required TextEditingController nameController,
    required TextEditingController iconController,
    required String selectedType,
    required int selectedColorValue,
    required ValueChanged<String?> onTypeChanged,
    required ValueChanged<int> onColorChanged,
    required VoidCallback onConfirm,
    required String confirmLabel,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20, top: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),

            // Name field
            _buildInputLabel('Category Name'),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: _inputDecoration('e.g., Italian, Vegan, Quick...'),
            ),
            const SizedBox(height: 16),

            // Icon field
            _buildInputLabel('Emoji Icon'),
            const SizedBox(height: 8),
            TextField(
              controller: iconController,
              decoration: _inputDecoration('e.g., 🍕', maxLengthEnforcement: true),
              maxLength: 2,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),

            // Type dropdown
            _buildInputLabel('Category Type'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: _inputDecoration(null),
              items: _categoryTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Row(
                    children: [
                      Icon(
                        _categoryTypeIcons[type] ?? Icons.label_rounded,
                        size: 18,
                        color: _categoryTypeColors[type] ?? Colors.blue,
                      ),
                      const SizedBox(width: 10),
                      Text(_formatCategoryType(type)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onTypeChanged,
            ),
            const SizedBox(height: 20),

            // Color picker
            _buildInputLabel('Color'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _categoryTypeColors.values.map((color) {
                final isSelected = selectedColorValue == color.value;
                return GestureDetector(
                  onTap: () => onColorChanged(color.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF1A1A2E)
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ]
                          : [],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      side: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(color: Color(0xFF666666))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: onConfirm,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      confirmLabel,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String? hint,
      {bool maxLengthEnforcement = false}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
      filled: true,
      fillColor: const Color(0xFFF7F8FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
      counterStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 11),
    );
  }

  Widget _buildInputLabel(String label) {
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

  void _showDeleteConfirmation(
    BuildContext context,
    CategoryProvider provider,
    Category category,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              'Delete Category?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${category.name}"? This action cannot be undone.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF666666),
            height: 1.5,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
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
                  onPressed: () {
                    provider.deleteCategory(category.id);
                    Navigator.pop(context);
                    _showSuccessSnackBar(
                        context, 'Category deleted successfully!');
                  },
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
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text(message,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatCategoryType(String type) {
    switch (type) {
      case 'meal_type':
        return 'Meal Type';
      case 'cuisine':
        return 'Cuisine';
      case 'dietary':
        return 'Dietary';
      case 'method':
        return 'Cooking Method';
      case 'difficulty':
        return 'Difficulty';
      case 'time':
        return 'Preparation Time';
      case 'occasion':
        return 'Occasion';
      default:
        return type;
    }
  }
}