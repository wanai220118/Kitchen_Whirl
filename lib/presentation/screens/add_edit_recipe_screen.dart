// lib/presentation/screens/add_edit_recipe_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:kitchen_whirl/data/models/recipe.dart';
import 'package:kitchen_whirl/data/models/category.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/presentation/providers/category_provider.dart';
import 'package:kitchen_whirl/utils/helpers.dart';
import 'package:kitchen_whirl/utils/constants.dart';
import 'package:kitchen_whirl/presentation/widgets/image_picker.dart'
    as custom_image_picker;

class AddEditRecipeScreen extends StatefulWidget {
  final Recipe? recipeToEdit;

  const AddEditRecipeScreen({super.key, this.recipeToEdit});

  @override
  State<AddEditRecipeScreen> createState() => _AddEditRecipeScreenState();
}

class _AddEditRecipeScreenState extends State<AddEditRecipeScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _seriesController = TextEditingController();
  final List<TextEditingController> _ingredientControllers = [];
  final List<TextEditingController> _instructionControllers = [];

  List<File> _selectedImages = [];
  List<String> _selectedCategoryIds = [];
  String _selectedDifficulty = 'easy';
  List<String> _selectedEquipment = [];
  int _prepTime = 15;
  int _cookTime = 15;
  int _servings = 1;

  bool _isLoading = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  static const Color _accent = Color(0xFFFF6B35);
  static const Color _bgColor = Color(0xFFFFF3EE);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.recipeToEdit != null) {
      final recipe = widget.recipeToEdit!;
      _titleController.text = recipe.title;
      _descriptionController.text = recipe.description;
      _notesController.text = recipe.notes;
      _seriesController.text = recipe.series;
      _selectedCategoryIds = List.from(recipe.categoryIds);
      _selectedDifficulty = recipe.difficulty;
      _selectedEquipment = List.from(recipe.equipment);
      _prepTime = recipe.prepTime;
      _cookTime = recipe.cookTime;
      _servings = recipe.servings;
      for (var ingredient in recipe.ingredients) {
        _ingredientControllers.add(TextEditingController(text: ingredient));
      }
      for (var instruction in recipe.instructions) {
        _instructionControllers.add(TextEditingController(text: instruction));
      }
    }
    if (_ingredientControllers.isEmpty) {
      _ingredientControllers.add(TextEditingController());
    }
    if (_instructionControllers.isEmpty) {
      _instructionControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _seriesController.dispose();
    for (var c in _ingredientControllers) {
      c.dispose();
    }
    for (var c in _instructionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final pickedFiles = await custom_image_picker.pickImages(context);
    if (pickedFiles != null) {
      setState(() => _selectedImages.addAll(pickedFiles));
    }
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      List<String> imagePaths = [];
      for (var image in _selectedImages) {
        final path =
            await AppHelpers.saveImage(image, AppConstants.recipeImagesDir);
        if (path != null) imagePaths.add(path);
      }

      final ingredients = _ingredientControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final instructions = _instructionControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final recipe = Recipe(
        id: widget.recipeToEdit?.id ?? AppHelpers.generateId(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        ingredients: ingredients,
        instructions: instructions,
        prepTime: _prepTime,
        cookTime: _cookTime,
        categoryIds: _selectedCategoryIds,
        difficulty: _selectedDifficulty,
        equipment: _selectedEquipment,
        imagePaths: imagePaths,
        notes: _notesController.text.trim(),
        servings: _servings,
        createdAt: widget.recipeToEdit?.createdAt ?? DateTime.now(),
        series: _seriesController.text.trim(),
      );

      final provider = Provider.of<RecipeProvider>(context, listen: false);
      final isEdit = widget.recipeToEdit != null;
      if (isEdit) {
        await provider.updateRecipe(recipe);
      } else {
        await provider.addRecipe(recipe);
      }

      if (mounted) {
        _showSnackBar(
          isEdit ? 'Recipe updated!' : 'Recipe saved!',
          const Color(0xFF2ECC71),
          Icons.check_circle_rounded,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar('Error saving recipe: $e', const Color(0xFFE74C3C),
          Icons.error_outline_rounded);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    IconData? icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
      prefixIcon: icon != null
          ? Icon(icon, color: _accent, size: 20)
          : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFFE74C3C), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final categories = categoryProvider.categories;
    final isEdit = widget.recipeToEdit != null;

    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Background orb
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _accent.withOpacity(0.08),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Custom header
                _buildHeader(isEdit),

                // Body
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: _accent),
                        )
                      : FadeTransition(
                          opacity: _fadeAnim,
                          child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                  20, 8, 20, 120),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  _buildImageSection(),
                                  const SizedBox(height: 28),
                                  _sectionHeader('Basic Information',
                                      Icons.info_outline_rounded),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _titleController,
                                    decoration: _fieldDecoration(
                                      label: 'Recipe Title *',
                                      icon: Icons.title_rounded,
                                      hint: 'e.g. Creamy Garlic Pasta',
                                    ),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Please enter a title'
                                            : null,
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _descriptionController,
                                    decoration: _fieldDecoration(
                                      label: 'Description',
                                      icon: Icons.notes_rounded,
                                      hint:
                                          'Brief description of your recipe…',
                                    ),
                                    maxLines: 3,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildTimeServingsRow(),
                                  const SizedBox(height: 12),
                                  _buildDifficultySelector(),
                                  const SizedBox(height: 16),
                                  _sectionHeader('Series / Chef',
                                      Icons.person_rounded),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: _seriesController,
                                    decoration: _fieldDecoration(
                                      label: 'Series / Chef (optional)',
                                      icon: Icons.person_outline_rounded,
                                      hint: 'e.g. Chef A, Dessert Series 2025',
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  _sectionHeader('Categories',
                                      Icons.label_rounded),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Select relevant categories for filtering',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[500]),
                                  ),
                                  const SizedBox(height: 14),
                                  _buildCategorySection(categories),
                                  const SizedBox(height: 28),
                                  _sectionHeader('Equipment Needed',
                                      Icons.kitchen_rounded),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Select all equipment required',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[500]),
                                  ),
                                  const SizedBox(height: 14),
                                  _buildEquipmentSection(),
                                  const SizedBox(height: 28),
                                  _buildIngredientsSection(),
                                  const SizedBox(height: 28),
                                  _buildInstructionsSection(),
                                  const SizedBox(height: 28),
                                  _sectionHeader(
                                      'Notes & Tips', Icons.lightbulb_rounded),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _notesController,
                                    decoration: _fieldDecoration(
                                      label: 'Notes & Tips',
                                      icon: Icons.lightbulb_outline_rounded,
                                      hint:
                                          'Any helpful tips or substitutions…',
                                    ),
                                    maxLines: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),

          // Bottom save button
          if (!_isLoading)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: _bgColor,
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveRecipe,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                              isEdit
                                  ? Icons.check_rounded
                                  : Icons.save_rounded,
                              size: 20),
                          const SizedBox(width: 10),
                          Text(
                            isEdit ? 'Update Recipe' : 'Save Recipe',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isEdit) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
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
                Text(
                  isEdit ? 'Edit Recipe' : 'New Recipe',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  isEdit
                      ? 'Make changes to your recipe'
                      : 'Share your culinary creation',
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _accent, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Recipe Photos', Icons.photo_library_rounded),
        const SizedBox(height: 6),
        Text(
          'Add photos of your finished dish',
          style: TextStyle(fontSize: 13, color: Colors.grey[500]),
        ),
        const SizedBox(height: 14),
        if (_selectedImages.isEmpty)
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _accent.withOpacity(0.25),
                    width: 1.5,
                    style: BorderStyle.solid),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.add_photo_alternate_rounded, color: _accent, size: 28),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tap to add photos',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('JPG, PNG supported',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey[400])),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length + 1,
              itemBuilder: (context, index) {
                if (index == _selectedImages.length) {
                  // Add more button
                  return GestureDetector(
                    onTap: _pickImages,
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: _accent.withOpacity(0.25), width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded,
                              color: _accent, size: 28),
                          const SizedBox(height: 6),
                          Text('Add More',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: _accent,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: EdgeInsets.only(right: 10, left: index == 0 ? 0 : 0),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _selectedImages[index],
                          width: 140,
                          height: 160,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => setState(
                              () => _selectedImages.removeAt(index)),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE74C3C),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded,
                                color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTimeServingsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildDropdownCard(
            label: 'Prep Time',
            icon: Icons.hourglass_top_rounded,
            value: _prepTime,
            items: [5, 10, 15, 20, 30, 45, 60],
            display: (v) => '$v min',
            onChanged: (v) => setState(() => _prepTime = v!),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildDropdownCard(
            label: 'Cook Time',
            icon: Icons.local_fire_department_rounded,
            value: _cookTime,
            items: [0, 5, 10, 15, 20, 30, 45, 60, 90],
            display: (v) => '$v min',
            onChanged: (v) => setState(() => _cookTime = v!),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildDropdownCard(
            label: 'Servings',
            icon: Icons.people_alt_rounded,
            value: _servings,
            items: List.generate(12, (i) => i + 1),
            display: (v) => '$v',
            onChanged: (v) => setState(() => _servings = v!),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownCard({
    required String label,
    required IconData icon,
    required int value,
    required List<int> items,
    required String Function(int) display,
    required void Function(int?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: _accent),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            DropdownButton<int>(
              value: value,
              isDense: true,
              isExpanded: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
              items: items
                  .map((v) => DropdownMenuItem(
                      value: v, child: Text(display(v))))
                  .toList(),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultySelector() {
    final options = AppConstants.difficultyOptions;
    final colors = {
      'easy': const Color(0xFF2ECC71),
      'medium': const Color(0xFFF39C12),
      'hard': const Color(0xFFE74C3C),
    };
    final icons = {
      'easy': Icons.sentiment_satisfied_alt_rounded,
      'medium': Icons.sentiment_neutral_rounded,
      'hard': Icons.sentiment_very_dissatisfied_rounded,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Difficulty',
            style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: options.map((opt) {
            final isSelected = _selectedDifficulty == opt;
            final color = colors[opt] ?? _accent;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDifficulty = opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                      right: opt != options.last ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? color : Colors.grey[200]!,
                      width: isSelected ? 2 : 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    children: [
                      Icon(icons[opt],
                          size: 22,
                          color: isSelected ? Colors.white : color),
                      const SizedBox(height: 4),
                      Text(
                        opt[0].toUpperCase() + opt.substring(1),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySection(List<Category> categories) {
    final categoryGroups = <String, List<Category>>{};
    for (var category in categories) {
      categoryGroups.putIfAbsent(category.type, () => []);
      categoryGroups[category.type]!.add(category);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: categoryGroups.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatCategoryType(entry.key),
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.value.map((category) {
                final isSelected =
                    _selectedCategoryIds.contains(category.id);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (isSelected) {
                      _selectedCategoryIds.remove(category.id);
                    } else {
                      _selectedCategoryIds.add(category.id);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? category.colorValue.withOpacity(0.15)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? category.colorValue
                            : Colors.grey[200]!,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${category.icon} ${category.name}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? category.colorValue
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEquipmentSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.equipmentOptions.map((equipment) {
        final isSelected = _selectedEquipment.contains(equipment);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) {
              _selectedEquipment.remove(equipment);
            } else {
              _selectedEquipment.add(equipment);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? _accent.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? _accent : Colors.grey[200]!,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Text(
              _formatEquipmentName(equipment),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? _accent : Colors.grey[600],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIngredientsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionHeader('Ingredients', Icons.egg_alt_rounded),
            _addButton(onTap: () => setState(() =>
                _ingredientControllers.add(TextEditingController()))),
          ],
        ),
        const SizedBox(height: 6),
        Text('List all ingredients with quantities',
            style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 14),
        ...List.generate(_ingredientControllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _accent),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _ingredientControllers[index],
                    decoration: _fieldDecoration(
                      label: 'Ingredient ${index + 1}',
                      hint: 'e.g. 2 cups flour',
                    ),
                    validator: (v) => (index == 0 &&
                            (v == null || v.trim().isEmpty))
                        ? 'At least one ingredient is required'
                        : null,
                  ),
                ),
                if (_ingredientControllers.length > 1)
                  _removeButton(onTap: () => setState(() {
                        _ingredientControllers[index].dispose();
                        _ingredientControllers.removeAt(index);
                      })),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInstructionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionHeader('Instructions', Icons.list_alt_rounded),
            _addButton(onTap: () => setState(() =>
                _instructionControllers.add(TextEditingController()))),
          ],
        ),
        const SizedBox(height: 6),
        Text('Step-by-step cooking instructions',
            style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        const SizedBox(height: 14),
        ...List.generate(_instructionControllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    color: _accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _instructionControllers[index],
                    decoration: _fieldDecoration(
                      label: 'Step ${index + 1}',
                      hint: 'Describe this cooking step…',
                    ),
                    maxLines: 3,
                    validator: (v) => (index == 0 &&
                            (v == null || v.trim().isEmpty))
                        ? 'At least one instruction is required'
                        : null,
                  ),
                ),
                if (_instructionControllers.length > 1)
                  _removeButton(onTap: () => setState(() {
                        _instructionControllers[index].dispose();
                        _instructionControllers.removeAt(index);
                      })),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _addButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add_rounded, size: 16, color: _accent),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _accent)),
          ],
        ),
      ),
    );
  }

  Widget _removeButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8, top: 10),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFE74C3C).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.remove_rounded,
            color: Color(0xFFE74C3C), size: 18),
      ),
    );
  }

  String _formatCategoryType(String type) {
    switch (type) {
      case 'meal_type': return 'MEAL TYPE';
      case 'cuisine': return 'CUISINE';
      case 'dietary': return 'DIETARY';
      case 'method': return 'COOKING METHOD';
      case 'difficulty': return 'DIFFICULTY';
      case 'time': return 'PREPARATION TIME';
      case 'occasion': return 'OCCASION';
      default: return type.toUpperCase();
    }
  }

  String _formatEquipmentName(String equipment) {
    switch (equipment) {
      case 'refrigerator': return '🧊 Refrigerator';
      case 'stovetop': return '🔥 Stovetop';
      case 'microwave': return '📱 Microwave';
      case 'oven': return '🔥 Oven';
      case 'blender': return '⚡ Blender';
      case 'mixer': return '🌀 Mixer';
      case 'no-cook': return '🥗 No Cooking';
      default: return equipment;
    }
  }
}