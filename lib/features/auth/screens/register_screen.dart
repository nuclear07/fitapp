import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/utils/validators.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/core/widgets/custom_text_field.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/providers/user_provider.dart';
import 'package:fitpro/routing/route_names.dart';

/// Registration screen with personal details, body metrics,
/// fitness-goal selection, and activity-level picker.
///
/// Presented as a scrollable single-page form with clear sections.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ─────────────────────────────────────────────────────────
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  // ── Selection State ─────────────────────────────────────────────────────
  String? _selectedGender;
  String? _selectedFitnessGoal;
  String? _selectedActivityLevel;
  bool _agreedToTerms = false;

  static const _genders = ['Male', 'Female', 'Other'];

  // ── Lifecycle ───────────────────────────────────────────────────────────

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedGender == null) {
      _showError('Please select your gender');
      return;
    }
    if (_selectedFitnessGoal == null) {
      _showError('Please select a fitness goal');
      return;
    }
    if (_selectedActivityLevel == null) {
      _showError('Please select your activity level');
      return;
    }
    if (!_agreedToTerms) {
      _showError('Please accept the Terms & Conditions');
      return;
    }

    ref.read(authProvider.notifier).clearError();
    await ref.read(authProvider.notifier).register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;
    final authState = ref.read(authProvider);

    if (authState.error != null) {
      _showError(authState.error!);
    } else if (authState.isAuthenticated) {
      // Save all the extra profile details that were collected
      await ref.read(userProfileProvider.notifier).updateProfile({
        'age': int.tryParse(_ageController.text.trim()),
        'gender': _selectedGender,
        'height': double.tryParse(_heightController.text.trim()),
        'weight': double.tryParse(_weightController.text.trim()),
        'fitness_goal': _selectedFitnessGoal,
        'activity_level': _selectedActivityLevel,
      });
      
      if (mounted) {
        context.goNamed(RouteNames.home);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ──────────────────────────────────────
            _buildHeader(context),

            // ── Form ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create Account',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 4),
                    Text(
                      'Start your fitness journey today',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.isDarkMode
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
                    const SizedBox(height: 24),

                    // ── Personal Details Section ─────────────────────
                    _sectionTitle('Personal Details'),
                    const SizedBox(height: 12),

                    FitProTextField(
                      label: 'Full Name',
                      hint: 'Enter your name',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: Validators.name,
                    ),
                    const SizedBox(height: 14),

                    FitProTextField(
                      label: 'Email',
                      hint: 'Enter your email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 14),

                    FitProTextField(
                      label: 'Password',
                      hint: 'Create a password',
                      controller: _passwordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 14),

                    FitProTextField(
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      controller: _confirmPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (val) => Validators.confirmPassword(
                        val,
                        _passwordController.text,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Gender Selection ─────────────────────────────
                    _sectionTitle('Gender'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: _genders.map((gender) {
                        final isSelected = _selectedGender == gender;
                        return ChoiceChip(
                          label: Text(gender),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedGender = gender),
                          selectedColor: AppColors.primary.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : context.isDarkMode
                                    ? AppColors.iosLabelPrimaryDark
                                    : AppColors.iosLabelPrimary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.grey300,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // ── Body Metrics ─────────────────────────────────
                    _sectionTitle('Body Metrics'),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: FitProTextField(
                            label: 'Age',
                            hint: 'e.g. 25',
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.cake_outlined,
                            textInputAction: TextInputAction.next,
                            validator: Validators.age,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FitProTextField(
                            label: 'Height (cm)',
                            hint: 'e.g. 175',
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.height_rounded,
                            textInputAction: TextInputAction.next,
                            validator: Validators.height,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    FitProTextField(
                      label: 'Weight (kg)',
                      hint: 'e.g. 70',
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.monitor_weight_outlined,
                      textInputAction: TextInputAction.next,
                      validator: Validators.weight,
                    ),
                    const SizedBox(height: 24),

                    // ── Fitness Goal ─────────────────────────────────
                    _sectionTitle('Fitness Goal'),
                    const SizedBox(height: 12),
                    _buildDropdown<String>(
                      value: _selectedFitnessGoal,
                      hint: 'Select your goal',
                      icon: Icons.emoji_events_outlined,
                      items: AppConstants.fitnessGoals,
                      onChanged: (val) =>
                          setState(() => _selectedFitnessGoal = val),
                    ),
                    const SizedBox(height: 20),

                    // ── Activity Level ───────────────────────────────
                    _sectionTitle('Activity Level'),
                    const SizedBox(height: 12),
                    _buildDropdown<String>(
                      value: _selectedActivityLevel,
                      hint: 'Select activity level',
                      icon: Icons.directions_run_rounded,
                      items: AppConstants.activityLevels,
                      onChanged: (val) =>
                          setState(() => _selectedActivityLevel = val),
                    ),
                    const SizedBox(height: 20),

                    // ── Terms & Conditions ───────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            onChanged: (v) =>
                                setState(() => _agreedToTerms = v ?? false),
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'I agree to the ',
                              style: context.textTheme.bodySmall,
                              children: [
                                TextSpan(
                                  text: 'Terms & Conditions',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // ── Register Button ──────────────────────────────
                    FitProButton.primary(
                      label: 'Create Account',
                      onPressed: isLoading ? null : _register,
                      isLoading: isLoading,
                      icon: Icons.person_add_alt_1_rounded,
                    ),
                    const SizedBox(height: 20),

                    // ── Login Link ───────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: context.textTheme.bodyMedium,
                        ),
                        GestureDetector(
                          onTap: () => context.pushNamed(RouteNames.login),
                          child: Text(
                            'Login',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Gradient Header ─────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: context.screenHeight * 0.22,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                // Back button
                IconButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.goNamed(RouteNames.login);
                    }
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_rounded,
                    color: AppColors.white,
                  ),
                ),
                const Spacer(),
              ],
            ),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_add_alt_1_rounded,
                size: 32,
                color: AppColors.white,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms)
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 500.ms,
                ),
          ],
        ),
      ),
    );
  }

  // ── Section Title ───────────────────────────────────────────────────────

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: context.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }

  // ── Styled Dropdown ─────────────────────────────────────────────────────

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = context.isDarkMode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.grey700 : AppColors.grey300,
        ),
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value as String?,
          hint: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.grey500),
              const SizedBox(width: 12),
              Text(hint, style: TextStyle(color: AppColors.grey500)),
            ],
          ),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          borderRadius: BorderRadius.circular(12),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Text(item),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
