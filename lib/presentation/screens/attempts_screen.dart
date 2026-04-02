// lib/presentation/screens/attempts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import 'package:kitchen_whirl/data/models/attempt.dart';
import 'package:kitchen_whirl/presentation/providers/recipe_provider.dart';
import 'package:kitchen_whirl/utils/helpers.dart';
import 'package:kitchen_whirl/utils/constants.dart';
import 'package:kitchen_whirl/presentation/widgets/image_picker.dart'
    as custom_image_picker;

class AttemptsScreen extends StatefulWidget {
  final String recipeId;
  final Attempt? attemptToEdit;
  final VoidCallback? onAttemptAdded;

  const AttemptsScreen({
    super.key,
    required this.recipeId,
    this.attemptToEdit,
    this.onAttemptAdded,
  });

  @override
  State<AttemptsScreen> createState() => _AttemptsScreenState();
}

class _AttemptsScreenState extends State<AttemptsScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _notesController = TextEditingController();
  final List<TextEditingController> _modificationControllers = [];

  File? _outcomeImage;
  double _rating = 0.0;
  DateTime _selectedDate = DateTime.now();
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
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.attemptToEdit != null) {
      final attempt = widget.attemptToEdit!;
      _notesController.text = attempt.notes;
      _rating = attempt.rating;
      _selectedDate = attempt.date;
      for (var mod in attempt.modifications) {
        _modificationControllers.add(TextEditingController(text: mod));
      }
    }
    if (_modificationControllers.isEmpty) {
      _modificationControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _notesController.dispose();
    for (var c in _modificationControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFiles = await custom_image_picker.pickImages(context);
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      setState(() => _outcomeImage = pickedFiles.first);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _accent,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveAttempt() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      String? imagePath;
      if (_outcomeImage != null) {
        imagePath = await AppHelpers.saveImage(
            _outcomeImage!, AppConstants.attemptImagesDir);
      }

      final modifications = _modificationControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final attempt = Attempt(
        id: widget.attemptToEdit?.id ?? AppHelpers.generateId(),
        recipeId: widget.recipeId,
        date: _selectedDate,
        notes: _notesController.text.trim(),
        outcomeImagePath: imagePath,
        rating: _rating,
        modifications: modifications,
      );

      final provider = Provider.of<RecipeProvider>(context, listen: false);
      final isEdit = widget.attemptToEdit != null;
      if (isEdit) {
        await provider.updateAttempt(attempt);
      } else {
        await provider.addAttempt(attempt);
      }

      _showSnackBar(
        isEdit ? 'Attempt updated!' : 'Attempt logged!',
        const Color(0xFF2ECC71),
        Icons.check_circle_rounded,
      );

      widget.onAttemptAdded?.call();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showSnackBar(
          'Error saving attempt: $e', const Color(0xFFE74C3C), Icons.error_outline_rounded);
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
      prefixIcon: icon != null ? Icon(icon, color: _accent, size: 20) : null,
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
        borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.attemptToEdit != null;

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
          Positioned(
            bottom: -80,
            left: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _accent.withOpacity(0.05),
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
                          child: CircularProgressIndicator(color: _accent))
                      : FadeTransition(
                          opacity: _fadeAnim,
                          child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 120),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Outcome photo
                                  _buildImageSection(),
                                  const SizedBox(height: 28),

                                  // Date picker
                                  _sectionHeader('Date of Attempt',
                                      Icons.calendar_today_rounded),
                                  const SizedBox(height: 12),
                                  _buildDatePicker(),
                                  const SizedBox(height: 28),

                                  // Rating
                                  _sectionHeader(
                                      'Your Rating', Icons.star_rounded),
                                  const SizedBox(height: 12),
                                  _buildRatingSection(),
                                  const SizedBox(height: 28),

                                  // Notes
                                  _sectionHeader('Notes & Observations',
                                      Icons.edit_note_rounded),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _notesController,
                                    decoration: _fieldDecoration(
                                      label: 'Notes',
                                      hint:
                                          'How did it turn out? Any surprises?',
                                      icon: Icons.notes_rounded,
                                    ),
                                    maxLines: 5,
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Please add some notes about your attempt'
                                            : null,
                                  ),
                                  const SizedBox(height: 28),

                                  // Modifications
                                  _buildModificationsSection(),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),

          // Sticky save button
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
                      onPressed: _saveAttempt,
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
                                : Icons.bookmark_added_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isEdit ? 'Update Attempt' : 'Log Attempt',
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
                  isEdit ? 'Edit Attempt' : 'Log Attempt',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  isEdit
                      ? 'Update your cooking notes'
                      : 'Record how this cook went',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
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
          child: Icon(icon, color: _accent, size: 17),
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
        _sectionHeader('Outcome Photo', Icons.photo_camera_rounded),
        const SizedBox(height: 6),
        Text(
          'Add a photo of how your dish turned out',
          style: TextStyle(fontSize: 13, color: Colors.grey[500]),
        ),
        const SizedBox(height: 14),
        if (_outcomeImage == null)
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _accent.withOpacity(0.25), width: 1.5),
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
                    child: const Icon(Icons.add_a_photo_rounded,
                        color: _accent, size: 26),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tap to capture your dish',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Show off your creation!',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey[400])),
                ],
              ),
            ),
          )
        else
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  _outcomeImage!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Gradient overlay at bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.45),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Change photo button
              Positioned(
                bottom: 12,
                left: 12,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.edit_rounded, size: 13, color: _accent),
                        SizedBox(width: 4),
                        Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Remove button
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () => setState(() => _outcomeImage = null),
                  child: Container(
                    width: 30,
                    height: 30,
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
      ],
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calendar_month_rounded,
                  color: _accent, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cooked on',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('EEEE, MMM dd yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Change',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSection() {
    final labels = ['', 'Terrible', 'Poor', 'Okay', 'Good', 'Amazing!'];
    final labelColors = [
      Colors.transparent,
      const Color(0xFFE74C3C),
      const Color(0xFFE67E22),
      const Color(0xFFF1C40F),
      const Color(0xFF2ECC71),
      const Color(0xFF27AE60),
    ];
    final ratingInt = _rating.round().clamp(0, 5);

    return Container(
      padding: const EdgeInsets.all(20),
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
          RatingBar.builder(
            initialRating: _rating,
            minRating: 0,
            direction: Axis.horizontal,
            allowHalfRating: true,
            itemCount: 5,
            itemSize: 40,
            itemPadding: const EdgeInsets.symmetric(horizontal: 6),
            itemBuilder: (context, _) => const Icon(
              Icons.star_rounded,
              color: Color(0xFFF39C12),
            ),
            unratedColor: Colors.grey[200],
            onRatingUpdate: (rating) => setState(() => _rating = rating),
          ),
          if (_rating > 0) ...[
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                '${_rating.toStringAsFixed(1)} · ${labels[ratingInt]}',
                key: ValueKey(_rating),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: labelColors[ratingInt],
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              'Tap to rate your cook',
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModificationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionHeader('Modifications', Icons.tune_rounded),
            GestureDetector(
              onTap: () => setState(() =>
                  _modificationControllers.add(TextEditingController())),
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
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'List any changes you made to the original recipe',
          style: TextStyle(fontSize: 13, color: Colors.grey[500]),
        ),
        const SizedBox(height: 14),
        ...List.generate(_modificationControllers.length, (index) {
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
                    child: Icon(Icons.edit_rounded, size: 13, color: _accent),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _modificationControllers[index],
                    decoration: _fieldDecoration(
                      label: 'Modification ${index + 1}',
                      hint: 'e.g. Used honey instead of sugar',
                    ),
                  ),
                ),
                if (_modificationControllers.length > 1)
                  GestureDetector(
                    onTap: () => setState(() {
                      _modificationControllers[index].dispose();
                      _modificationControllers.removeAt(index);
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE74C3C).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.remove_rounded,
                          color: Color(0xFFE74C3C), size: 18),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}