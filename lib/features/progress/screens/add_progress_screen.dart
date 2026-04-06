import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/core/widgets/custom_text_field.dart';
import 'package:fitpro/models/progress_model.dart';
import 'package:fitpro/providers/progress_provider.dart';
import 'package:fitpro/providers/auth_provider.dart';

/// Screen for adding new progress entry (weight, measurements, photo).
class AddProgressScreen extends ConsumerStatefulWidget {
  const AddProgressScreen({super.key});

  @override
  ConsumerState<AddProgressScreen> createState() => _AddProgressScreenState();
}

class _AddProgressScreenState extends ConsumerState<AddProgressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _bodyFatController = TextEditingController();
  final _chestController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipsController = TextEditingController();
  final _armsController = TextEditingController();
  final _thighsController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  String? _photoPath;
  bool _isSaving = false;

  @override
  void dispose() {
    _weightController.dispose();
    _bodyFatController.dispose();
    _chestController.dispose();
    _waistController.dispose();
    _hipsController.dispose();
    _armsController.dispose();
    _thighsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text('Take Photo', style: GoogleFonts.poppins()),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text('Choose from Gallery', style: GoogleFonts.poppins()),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    
    if (source != null) {
      final image = await picker.pickImage(source: source, maxWidth: 1080);
      if (image != null) {
        setState(() => _photoPath = image.path);
      }
    }
  }

  Future<void> _saveProgress() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      final weight = double.tryParse(_weightController.text);
      final bodyFat = double.tryParse(_bodyFatController.text);
      
      Map<String, double>? measurements;
      if (_chestController.text.isNotEmpty ||
          _waistController.text.isNotEmpty ||
          _hipsController.text.isNotEmpty ||
          _armsController.text.isNotEmpty ||
          _thighsController.text.isNotEmpty) {
        measurements = {};
        if (_chestController.text.isNotEmpty) {
          measurements['chest'] = double.parse(_chestController.text);
        }
        if (_waistController.text.isNotEmpty) {
          measurements['waist'] = double.parse(_waistController.text);
        }
        if (_hipsController.text.isNotEmpty) {
          measurements['hips'] = double.parse(_hipsController.text);
        }
        if (_armsController.text.isNotEmpty) {
          measurements['arms'] = double.parse(_armsController.text);
        }
        if (_thighsController.text.isNotEmpty) {
          measurements['thighs'] = double.parse(_thighsController.text);
        }
      }
      
      // Get user ID
      final authState = ref.read(authProvider);
      final userId = authState.user?.id ?? 'demo_user_001';
      
      // Create progress entry
      final entry = ProgressModel(
        id: 'progress_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        date: _selectedDate,
        weight: weight,
        bodyFatPercentage: bodyFat,
        measurements: measurements,
        photoUrl: _photoPath,
      );
      
      await ref.read(progressProvider.notifier).addEntry(entry);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Progress saved!', style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save progress', style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: IconThemeData(
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        ),
        title: Text(
          'Add Progress',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProgress,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isSaving ? AppColors.grey500 : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Date picker
            _SectionHeader('Date', isDark),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.grey700 : AppColors.grey300,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate.formatted,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? AppColors.grey500 : AppColors.grey400,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Weight & Body Fat
            _SectionHeader('Body Metrics', isDark),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FitProTextField(
                    controller: _weightController,
                    label: 'Weight (kg)',
                    hint: 'e.g. 70',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value?.isNotEmpty == true) {
                        if (double.tryParse(value!) == null) {
                          return 'Invalid number';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FitProTextField(
                    controller: _bodyFatController,
                    label: 'Body Fat (%)',
                    hint: 'e.g. 15',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value?.isNotEmpty == true) {
                        final parsed = double.tryParse(value!);
                        if (parsed == null || parsed < 0 || parsed > 100) {
                          return 'Invalid %';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Measurements
            _SectionHeader('Measurements (optional)', isDark),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FitProTextField(
                    controller: _chestController,
                    label: 'Chest (cm)',
                    hint: 'cm',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FitProTextField(
                    controller: _waistController,
                    label: 'Waist (cm)',
                    hint: 'cm',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FitProTextField(
                    controller: _hipsController,
                    label: 'Hips (cm)',
                    hint: 'cm',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FitProTextField(
                    controller: _armsController,
                    label: 'Arms (cm)',
                    hint: 'cm',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FitProTextField(
              controller: _thighsController,
              label: 'Thighs (cm)',
              hint: 'cm',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),

            const SizedBox(height: 24),

            // Progress Photo
            _SectionHeader('Progress Photo (optional)', isDark),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickPhoto,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.grey700 : AppColors.grey300,
                    style: _photoPath == null ? BorderStyle.solid : BorderStyle.none,
                  ),
                ),
                child: _photoPath == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_rounded,
                            size: 40,
                            color: isDark ? AppColors.grey600 : AppColors.grey400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add Photo',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: isDark ? AppColors.grey500 : AppColors.grey500,
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                _photoPath!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.grey200,
                                  child: const Icon(Icons.image, size: 40),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              onPressed: () => setState(() => _photoPath = null),
                              icon: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 32),

            // Save button
            FitProButton.primary(
              label: 'Save Progress',
              icon: Icons.check_rounded,
              isLoading: _isSaving,
              onPressed: _saveProgress,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  final bool isDark;

  const _SectionHeader(this.text, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      ),
    );
  }
}
