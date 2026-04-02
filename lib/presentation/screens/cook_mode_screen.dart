// lib/presentation/screens/cook_mode_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kitchen_whirl/data/models/recipe.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';

class CookModeScreen extends StatefulWidget {
  final String recipeId;

  const CookModeScreen({super.key, required this.recipeId});

  @override
  State<CookModeScreen> createState() => _CookModeScreenState();
}

class _CookModeScreenState extends State<CookModeScreen>
    with TickerProviderStateMixin {
  Recipe? _recipe;
  late PageController _pageController;
  int _currentStep = 0;

  // Timer
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isTimerRunning = false;

  // Checklists
  final Set<int> _checkedIngredients = {};
  final Set<int> _checkedSteps = {};

  // Tab: 0 = ingredients, 1 = steps
  int _activeTab = 1;

  late AnimationController _timerPulseController;
  late Animation<double> _timerPulse;
  late AnimationController _bgAnimController;
  late Animation<double> _bgAnim;

  static const Color _accent = Color(0xFFFF6B35);
  static const Color _bgColor = Color(0xFFFFF3EE);

  @override
  void initState() {
    super.initState();
    _loadRecipe();
    _pageController = PageController();

    _timerPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _timerPulse = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _timerPulseController, curve: Curves.easeInOut),
    );

    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    _bgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_bgAnimController);
  }

  void _loadRecipe() {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    _recipe = provider.getRecipe(widget.recipeId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _timerPulseController.dispose();
    _bgAnimController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      _timerPulseController.stop();
      setState(() => _isTimerRunning = false);
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsedSeconds++);
      });
      _timerPulseController.repeat(reverse: true);
      setState(() => _isTimerRunning = true);
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    _timerPulseController.stop();
    _timerPulseController.reset();
    setState(() {
      _elapsedSeconds = 0;
      _isTimerRunning = false;
    });
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _ingredientProgress =>
      _recipe == null || _recipe!.ingredients.isEmpty
          ? 0
          : _checkedIngredients.length / _recipe!.ingredients.length;

  double get _stepProgress =>
      _recipe == null || _recipe!.instructions.isEmpty
          ? 0
          : _checkedSteps.length / _recipe!.instructions.length;

  @override
  Widget build(BuildContext context) {
    if (_recipe == null) {
      return Scaffold(
        backgroundColor: _bgColor,
        body: const Center(
            child: CircularProgressIndicator(color: _accent)),
      );
    }

    final recipe = _recipe!;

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
                    top: -50 + (t * 14),
                    right: -50 + (t * 10),
                    child: _Orb(size: 200, color: _accent.withOpacity(0.09)),
                  ),
                  Positioned(
                    bottom: -60 + (t * 12),
                    left: -40,
                    child: _Orb(size: 220, color: _accent.withOpacity(0.06)),
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(recipe),

                // Timer card
                _buildTimerCard(),

                const SizedBox(height: 16),

                // Progress pills
                _buildProgressRow(recipe),

                const SizedBox(height: 16),

                // Tab toggle
                _buildTabToggle(),

                const SizedBox(height: 14),

                // Content
                Expanded(
                  child: _activeTab == 0
                      ? _buildIngredientsTab(recipe)
                      : _buildStepsTab(recipe),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Recipe recipe) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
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
                  'Cook Mode',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _accent,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  recipe.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
          ),
          // Completion badge
          if (_stepProgress == 1.0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFF2ECC71).withOpacity(0.4)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded,
                      size: 14, color: Color(0xFF2ECC71)),
                  SizedBox(width: 4),
                  Text(
                    'Done!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2ECC71),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimerCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isTimerRunning
                ? [const Color(0xFFFF6B35), const Color(0xFFFF8C5A)]
                : [const Color(0xFF2C3E50), const Color(0xFF34495E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: (_isTimerRunning ? _accent : const Color(0xFF2C3E50))
                  .withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Timer display
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cooking Timer',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.65),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedBuilder(
                    animation: _timerPulse,
                    builder: (context, child) => Transform.scale(
                      scale: _isTimerRunning ? _timerPulse.value : 1.0,
                      alignment: Alignment.centerLeft,
                      child: child,
                    ),
                    child: Text(
                      _formatTime(_elapsedSeconds),
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Controls
            Column(
              children: [
                // Play/Pause
                GestureDetector(
                  onTap: _toggleTimer,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.3), width: 1.5),
                    ),
                    child: Icon(
                      _isTimerRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Reset
                GestureDetector(
                  onTap: _elapsedSeconds > 0 ? _resetTimer : null,
                  child: Opacity(
                    opacity: _elapsedSeconds > 0 ? 1.0 : 0.35,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.refresh_rounded,
                          color: Colors.white, size: 16),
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

  Widget _buildProgressRow(Recipe recipe) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _ProgressPill(
              label: 'Ingredients',
              progress: _ingredientProgress,
              done: _checkedIngredients.length,
              total: recipe.ingredients.length,
              color: const Color(0xFF3498DB),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ProgressPill(
              label: 'Steps',
              progress: _stepProgress,
              done: _checkedSteps.length,
              total: recipe.instructions.length,
              color: const Color(0xFF2ECC71),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            _TabBtn(
              label: 'Ingredients',
              icon: Icons.egg_alt_rounded,
              isActive: _activeTab == 0,
              badge: '${_checkedIngredients.length}/${_recipe!.ingredients.length}',
              onTap: () => setState(() => _activeTab = 0),
            ),
            _TabBtn(
              label: 'Steps',
              icon: Icons.format_list_numbered_rounded,
              isActive: _activeTab == 1,
              badge: '${_currentStep + 1}/${_recipe!.instructions.length}',
              onTap: () => setState(() => _activeTab = 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientsTab(Recipe recipe) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: recipe.ingredients.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final ingredient = recipe.ingredients[index];
        final checked = _checkedIngredients.contains(index);
        return GestureDetector(
          onTap: () => setState(() {
            if (checked) {
              _checkedIngredients.remove(index);
            } else {
              _checkedIngredients.add(index);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: checked
                  ? const Color(0xFF3498DB).withOpacity(0.08)
                  : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: checked
                    ? const Color(0xFF3498DB).withOpacity(0.4)
                    : Colors.grey[200]!,
                width: checked ? 1.5 : 1,
              ),
              boxShadow: checked
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: checked
                        ? const Color(0xFF3498DB)
                        : Colors.grey[100],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: checked
                          ? const Color(0xFF3498DB)
                          : Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                  child: checked
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ingredient,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: checked
                          ? Colors.grey[400]
                          : const Color(0xFF1A1A2E),
                      decoration:
                          checked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepsTab(Recipe recipe) {
    return Column(
      children: [
        // Step card (PageView)
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: recipe.instructions.length,
            onPageChanged: (index) => setState(() => _currentStep = index),
            itemBuilder: (context, index) {
              final stepText = recipe.instructions[index];
              final checked = _checkedSteps.contains(index);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step badge + status
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _accent.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Step ${index + 1} of ${recipe.instructions.length}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[400],
                                      fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  checked ? '✓ Completed' : 'In Progress',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: checked
                                        ? const Color(0xFF2ECC71)
                                        : _accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Mark done button
                          GestureDetector(
                            onTap: () => setState(() {
                              if (checked) {
                                _checkedSteps.remove(index);
                              } else {
                                _checkedSteps.add(index);
                              }
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: checked
                                    ? const Color(0xFF2ECC71).withOpacity(0.1)
                                    : _accent.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: checked
                                      ? const Color(0xFF2ECC71)
                                          .withOpacity(0.4)
                                      : _accent.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                checked ? 'Undo' : 'Mark Done',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: checked
                                      ? const Color(0xFF2ECC71)
                                      : _accent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Instruction text
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            stepText,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.65,
                              color: checked
                                  ? Colors.grey[400]
                                  : const Color(0xFF2C3E50),
                              fontWeight: FontWeight.w500,
                              decoration: checked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Step navigation
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Row(
            children: [
              // Prev
              _NavButton(
                icon: Icons.chevron_left_rounded,
                enabled: _currentStep > 0,
                onTap: () => _pageController.previousPage(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                ),
              ),

              // Step dots
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _recipe!.instructions.length,
                    (index) {
                      final isActive = _currentStep == index;
                      final isDone = _checkedSteps.contains(index);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 20 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: isDone
                              ? const Color(0xFF2ECC71)
                              : isActive
                                  ? _accent
                                  : Colors.grey[300],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Next
              _NavButton(
                icon: Icons.chevron_right_rounded,
                enabled:
                    _currentStep < _recipe!.instructions.length - 1,
                onTap: () => _pageController.nextPage(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                ),
                isPrimary: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Supporting Widgets ───────────────────────────────────────────────────────

class _ProgressPill extends StatelessWidget {
  final String label;
  final double progress;
  final int done;
  final int total;
  final Color color;

  const _ProgressPill({
    required this.label,
    required this.progress,
    required this.done,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500])),
              Text('$done/$total',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[100],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final String badge;
  final VoidCallback onTap;

  const _TabBtn({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.badge,
    required this.onTap,
  });

  static const Color _accent = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.07),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: isActive ? _accent : Colors.grey[400]),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isActive ? _accent : Colors.grey[400])),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? _accent.withOpacity(0.1)
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badge,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isActive ? _accent : Colors.grey[400])),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool isPrimary;

  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.isPrimary = false,
  });

  static const Color _accent = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: !enabled
              ? Colors.grey[100]
              : isPrimary
                  ? _accent
                  : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled && isPrimary
              ? [
                  BoxShadow(
                    color: _accent.withOpacity(0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  )
                ]
              : enabled
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ]
                  : [],
        ),
        child: Icon(
          icon,
          size: 26,
          color: !enabled
              ? Colors.grey[300]
              : isPrimary
                  ? Colors.white
                  : const Color(0xFF1A1A2E),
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