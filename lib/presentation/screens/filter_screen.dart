// lib/presentation/screens/filter_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/utils/constants.dart';
import 'package:kitchen_whirl/utils/helpers.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen>
    with SingleTickerProviderStateMixin {
  late List<String> _selectedCategoryIds;
  late String? _selectedDifficulty;
  late List<String> _selectedEquipment;
  late int? _selectedMaxTime;
  late TextEditingController _searchController;
  late String? _selectedSeries;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  static const Color _accent = Color(0xFFFF6B35);
  static const Color _bgColor = Color(0xFFFFF3EE);

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    _selectedCategoryIds = List.from(provider.selectedCategoryIds);
    _selectedDifficulty = provider.selectedDifficulty;
    _selectedEquipment = List.from(provider.selectedEquipment);
    _selectedMaxTime = provider.maxTime;
    _selectedSeries = provider.selectedSeries;
    _searchController =
        TextEditingController(text: provider.searchQuery ?? '');

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _slideController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedCategoryIds.isNotEmpty) count++;
    if (_selectedDifficulty != null) count++;
    if (_selectedEquipment.isNotEmpty) count++;
    if (_selectedMaxTime != null) count++;
    if (_selectedSeries != null && _selectedSeries!.isNotEmpty) count++;
    if (_searchController.text.isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecipeProvider>(context);
    final categories = provider.categories;
    final seriesOptions = provider.recipes
        .map((r) => r.series.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Top-right orb
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _accent.withOpacity(0.08),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),

                // Scrollable filter content
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Search bar
                            _buildSearchBar(provider),
                            const SizedBox(height: 28),

                            // Difficulty
                            _buildDifficultySection(),
                            const SizedBox(height: 28),

                            // Series
                            if (seriesOptions.isNotEmpty) ...[
                              _buildSeriesSection(seriesOptions),
                              const SizedBox(height: 28),
                            ],

                            // Max Time
                            _buildTimeSection(),
                            const SizedBox(height: 28),

                            // Equipment
                            _buildEquipmentSection(),
                            const SizedBox(height: 28),

                            // Categories
                            _buildCategorySection(categories),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom action bar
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
                child: Row(
                  children: [
                    // Clear button
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _clearAllFilters,
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.grey[200]!, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.close_rounded,
                                  size: 16, color: Colors.grey[500]),
                              const SizedBox(width: 6),
                              Text(
                                'Clear All',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Apply button
                    Expanded(
                      flex: 3,
                      child: GestureDetector(
                        onTap: _applyFilters,
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: _accent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: _accent.withOpacity(0.38),
                                blurRadius: 18,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              const Text(
                                'Apply Filters',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              if (_activeFilterCount > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$_activeFilterCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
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
                  'Filter Recipes',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  'Refine your recipe search',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          // Active filter badge
          if (_activeFilterCount > 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: _accent.withOpacity(0.3), width: 1),
              ),
              child: Text(
                '$_activeFilterCount active',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(RecipeProvider provider) {
    return TextField(
      controller: _searchController,
      onChanged: (v) {
        provider.setSearchQuery(v);
        setState(() {});
      },
      decoration: InputDecoration(
        hintText: 'Search recipes by name…',
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: _accent, size: 22),
        suffixIcon: _searchController.text.isNotEmpty
            ? GestureDetector(
                onTap: () {
                  _searchController.clear();
                  provider.setSearchQuery('');
                  setState(() {});
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close_rounded,
                      size: 15, color: Colors.grey[500]),
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _accent, width: 2),
        ),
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
          child: Icon(icon, color: _accent, size: 17),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySection() {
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
        _sectionHeader('Difficulty', Icons.speed_rounded),
        const SizedBox(height: 14),
        Row(
          children: options.map((opt) {
            final isSelected = _selectedDifficulty == opt;
            final color = colors[opt] ?? _accent;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() =>
                    _selectedDifficulty = isSelected ? null : opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                      right: opt != options.last ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? color : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? color : Colors.grey[200]!,
                      width: isSelected ? 2 : 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ],
                  ),
                  child: Column(
                    children: [
                      Icon(icons[opt],
                          size: 24,
                          color: isSelected ? Colors.white : color),
                      const SizedBox(height: 5),
                      Text(
                        opt[0].toUpperCase() + opt.substring(1),
                        style: TextStyle(
                          fontSize: 12,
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

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Max Prep Time', Icons.timer_rounded),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.timeFilters.entries.map((entry) {
            final isSelected = _selectedMaxTime == entry.value;
            return GestureDetector(
              onTap: () => setState(() =>
                  _selectedMaxTime = isSelected ? null : entry.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected ? _accent : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? _accent : Colors.grey[200]!,
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: _accent.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_rounded,
                      size: 13,
                      color: isSelected ? Colors.white : Colors.grey[500],
                    ),
                    const SizedBox(width: 5),
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color:
                            isSelected ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEquipmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Equipment', Icons.kitchen_rounded),
        const SizedBox(height: 14),
        Wrap(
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _accent.withOpacity(0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? _accent : Colors.grey[200]!,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  _formatEquipmentName(equipment),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? _accent : Colors.grey[600],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySection(List categories) {
    final categoryGroups = <String, List>{};
    for (var category in categories) {
      categoryGroups.putIfAbsent(category.type, () => []);
      categoryGroups[category.type]!.add(category);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Categories', Icons.label_rounded),
        const SizedBox(height: 14),
        ...categoryGroups.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatCategoryType(entry.key).toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[500],
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entry.value.map((category) {
                  final isSelected =
                      _selectedCategoryIds.contains(category.id);
                  final color = category.colorValue as Color;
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
                            ? color.withOpacity(0.12)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? color
                              : Colors.grey[200]!,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        '${category.icon} ${category.name}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? color : Colors.grey[600],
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
      ],
    );
  }

  void _applyFilters() {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    provider.setSelectedCategories(_selectedCategoryIds);
    provider.setSelectedDifficulty(_selectedDifficulty);
    provider.setSelectedEquipment(_selectedEquipment);
    provider.setMaxTime(_selectedMaxTime);
    provider.setSelectedSeries(_selectedSeries);
    Navigator.pop(context);
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCategoryIds = [];
      _selectedDifficulty = null;
      _selectedEquipment = [];
      _selectedMaxTime = null;
      _searchController.clear();
    });
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    provider.setSearchQuery('');
  }

  String _formatCategoryType(String type) {
    switch (type) {
      case 'meal_type': return 'Meal Type';
      case 'cuisine': return 'Cuisine';
      case 'dietary': return 'Dietary';
      case 'method': return 'Cooking Method';
      case 'difficulty': return 'Difficulty';
      case 'time': return 'Time Required';
      case 'occasion': return 'Occasion';
      default: return type;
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

  Widget _buildSeriesSection(List<String> seriesOptions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Series / Chef', Icons.person_rounded),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: seriesOptions.map((series) {
            final isSelected = _selectedSeries == series;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSeries = isSelected ? null : series;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? _accent.withOpacity(0.12) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? _accent : Colors.grey[200]!,
                    width: isSelected ? 1.8 : 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_rounded,
                        size: 15,
                        color: isSelected ? _accent : Colors.grey[500]),
                    const SizedBox(width: 6),
                    Text(
                      series,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? _accent : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}