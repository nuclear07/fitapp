import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/utils/validators.dart';
import 'package:fitpro/providers/user_provider.dart';

/// Edit profile form with iOS-style minimalist design.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String? _selectedGender;
  String? _selectedGoal;
  String? _selectedActivity;
  File? _newPhoto;
  bool _initialized = false;

  static const _genders = ['Male', 'Female', 'Other'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initFields();
  }

  void _initFields() {
    if (_initialized) return;
    final user = ref.read(userProfileProvider).user;
    if (user == null) return;
    _nameCtrl.text = user.name;
    _emailCtrl.text = user.email;
    _ageCtrl.text = user.age?.toString() ?? '';
    _heightCtrl.text = user.height?.toString() ?? '';
    _weightCtrl.text = user.weight?.toString() ?? '';
    
    // Safely set gender - only if it exists in the list
    _selectedGender = _genders.contains(user.gender) ? user.gender : null;
    
    // Safely set goal - only if it exists in the list
    _selectedGoal = AppConstants.fitnessGoals.contains(user.fitnessGoal) 
        ? user.fitnessGoal 
        : null;
    
    // Safely set activity - only if it exists in the list
    _selectedActivity = AppConstants.activityLevels.contains(user.activityLevel) 
        ? user.activityLevel 
        : null;
    
    _initialized = true;
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = await showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Change Photo', style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text('Take Photo', style: GoogleFonts.poppins()),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text('Choose from Library', style: GoogleFonts.poppins()),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          isDestructiveAction: true,
          child: Text('Cancel', style: GoogleFonts.poppins()),
        ),
      ),
    );

    if (source != null) {
      final file = await picker.pickImage(
        source: source,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (file != null) {
        setState(() => _newPhoto = File(file.path));
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updates = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'age': int.tryParse(_ageCtrl.text.trim()),
      'gender': _selectedGender,
      'height': double.tryParse(_heightCtrl.text.trim()),
      'weight': double.tryParse(_weightCtrl.text.trim()),
      'fitness_goal': _selectedGoal,
      'activity_level': _selectedActivity,
    };

    await ref.read(userProfileProvider.notifier).updateProfile(updates);

    if (_newPhoto != null) {
      await ref.read(userProfileProvider.notifier).uploadProfilePhoto(_newPhoto);
    }

    if (!mounted) return;

    final state = ref.read(userProfileProvider);
    if (state.error != null) {
      _showSnackBar('Error: ${state.error}', isError: true);
      return;
    }

    _showSnackBar('Profile updated!', isError: false);
    Navigator.pop(context);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showPicker({
    required String title,
    required List<String> items,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.only(top: 6),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 16)),
                    ),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Done',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Picker
              Expanded(
                child: CupertinoPicker(
                  magnification: 1.22,
                  squeeze: 1.2,
                  useMagnifier: true,
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(
                    initialItem: currentValue != null 
                        ? items.indexOf(currentValue).clamp(0, items.length - 1)
                        : 0,
                  ),
                  onSelectedItemChanged: (index) {
                    onChanged(items[index]);
                  },
                  children: items.map((item) => Center(
                    child: Text(
                      item,
                      style: GoogleFonts.poppins(fontSize: 18),
                    ),
                  )).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final userState = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
        ),
        leadingWidth: 80,
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        centerTitle: true,
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.only(right: 16),
            onPressed: userState.isLoading ? null : _save,
            child: userState.isLoading
                ? const CupertinoActivityIndicator()
                : Text(
                    'Done',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const SizedBox(height: 20),

            // ─── Avatar ─────────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: isDark ? AppColors.grey700 : AppColors.grey200,
                      backgroundImage: _newPhoto != null
                          ? FileImage(_newPhoto!)
                          : (userState.user?.profileImage != null
                              ? NetworkImage(userState.user!.profileImage!)
                                  as ImageProvider
                              : null),
                      child: _newPhoto == null && userState.user?.profileImage == null
                          ? Icon(
                              CupertinoIcons.person_fill,
                              size: 40,
                              color: isDark ? AppColors.grey500 : AppColors.grey400,
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Change Photo',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ─── Personal Info Section ──────────────────────
            _SectionHeader('PERSONAL INFORMATION', isDark),
            _IOSGroupedContainer(
              isDark: isDark,
              children: [
                _IOSTextField(
                  label: 'Name',
                  controller: _nameCtrl,
                  placeholder: 'Enter your name',
                  validator: Validators.name,
                  isDark: isDark,
                ),
                _IOSDivider(isDark),
                _IOSTextField(
                  label: 'Email',
                  controller: _emailCtrl,
                  placeholder: 'Email address',
                  enabled: false,
                  isDark: isDark,
                ),
                _IOSDivider(isDark),
                _IOSTextField(
                  label: 'Age',
                  controller: _ageCtrl,
                  placeholder: 'Your age',
                  keyboardType: TextInputType.number,
                  validator: Validators.age,
                  isDark: isDark,
                ),
                _IOSDivider(isDark),
                _IOSPickerField(
                  label: 'Gender',
                  value: _selectedGender,
                  placeholder: 'Select gender',
                  onTap: () => _showPicker(
                    title: 'Gender',
                    items: _genders,
                    currentValue: _selectedGender,
                    onChanged: (v) => setState(() => _selectedGender = v),
                  ),
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Body Metrics Section ───────────────────────
            _SectionHeader('BODY METRICS', isDark),
            _IOSGroupedContainer(
              isDark: isDark,
              children: [
                _IOSTextField(
                  label: 'Height',
                  controller: _heightCtrl,
                  placeholder: 'cm',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.height,
                  isDark: isDark,
                  suffix: Text(
                    'cm',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark ? AppColors.grey500 : AppColors.grey600,
                    ),
                  ),
                ),
                _IOSDivider(isDark),
                _IOSTextField(
                  label: 'Weight',
                  controller: _weightCtrl,
                  placeholder: 'kg',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.weight,
                  isDark: isDark,
                  suffix: Text(
                    'kg',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark ? AppColors.grey500 : AppColors.grey600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Fitness Settings Section ───────────────────
            _SectionHeader('FITNESS SETTINGS', isDark),
            _IOSGroupedContainer(
              isDark: isDark,
              children: [
                _IOSPickerField(
                  label: 'Fitness Goal',
                  value: _selectedGoal,
                  placeholder: 'Select your goal',
                  onTap: () => _showPicker(
                    title: 'Fitness Goal',
                    items: AppConstants.fitnessGoals,
                    currentValue: _selectedGoal,
                    onChanged: (v) => setState(() => _selectedGoal = v),
                  ),
                  isDark: isDark,
                ),
                _IOSDivider(isDark),
                _IOSPickerField(
                  label: 'Activity Level',
                  value: _selectedActivity,
                  placeholder: 'Select activity level',
                  onTap: () => _showPicker(
                    title: 'Activity Level',
                    items: AppConstants.activityLevels,
                    currentValue: _selectedActivity,
                    onChanged: (v) => setState(() => _selectedActivity = v),
                  ),
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

// ─── iOS-style Section Header ─────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionHeader(this.title, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.grey500 : AppColors.grey600,
          letterSpacing: -0.08,
        ),
      ),
    );
  }
}

// ─── iOS-style Grouped Container ──────────────────────────────────────────

class _IOSGroupedContainer extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _IOSGroupedContainer({
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: children),
    );
  }
}

// ─── iOS-style Divider ────────────────────────────────────────────────────

class _IOSDivider extends StatelessWidget {
  final bool isDark;

  const _IOSDivider(this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Divider(
        height: 1,
        thickness: 0.5,
        color: isDark ? AppColors.grey700 : AppColors.grey200,
      ),
    );
  }
}

// ─── iOS-style Text Field Row ─────────────────────────────────────────────

class _IOSTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final bool enabled;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final bool isDark;

  const _IOSTextField({
    required this.label,
    required this.controller,
    required this.placeholder,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffix,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: controller,
              enabled: enabled,
              keyboardType: keyboardType,
              validator: validator,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: enabled
                    ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                    : (isDark ? AppColors.grey500 : AppColors.grey600),
              ),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: GoogleFonts.poppins(
                  fontSize: 15,
                  color: isDark ? AppColors.grey600 : AppColors.grey400,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                errorStyle: GoogleFonts.poppins(fontSize: 11),
                suffixIcon: suffix != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: suffix,
                      )
                    : null,
                suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── iOS-style Picker Field Row ───────────────────────────────────────────

class _IOSPickerField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final bool isDark;

  const _IOSPickerField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value ?? placeholder,
                textAlign: TextAlign.right,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: value != null
                      ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                      : (isDark ? AppColors.grey600 : AppColors.grey400),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: isDark ? AppColors.grey600 : AppColors.grey400,
            ),
          ],
        ),
      ),
    );
  }
}
