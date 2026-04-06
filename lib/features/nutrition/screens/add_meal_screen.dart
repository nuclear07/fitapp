import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/core/widgets/custom_text_field.dart';
import 'package:fitpro/models/food_model.dart';
import 'package:fitpro/models/meal_model.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/providers/nutrition_provider.dart';
import 'package:fitpro/routing/route_names.dart';

/// Screen for adding a meal entry – either by searching the food database
/// or by manually entering a custom food item.
class AddMealScreen extends ConsumerStatefulWidget {
  /// Pre-selected category passed from the nutrition screen.
  final String? initialCategory;

  const AddMealScreen({super.key, this.initialCategory});

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedCategory;
  FoodModel? _selectedFood;
  double _servings = 1.0;

  // Custom food fields
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();
  final _servingSizeController = TextEditingController(text: '1 serving');

  bool _isCustomMode = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        widget.initialCategory ?? AppConstants.mealCategories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _servingSizeController.dispose();
    super.dispose();
  }

  // ── Navigation ────────────────────────────────────────────────────────

  Future<void> _openFoodSearch() async {
    final result = await context.pushNamed<FoodModel>(RouteNames.foodSearch);
    if (result != null && mounted) {
      setState(() {
        _selectedFood = result;
        
        // Auto-populate custom fields for customization
        _nameController.text = result.name;
        _caloriesController.text = result.calories.toStringAsFixed(0);
        _proteinController.text = result.protein.toStringAsFixed(1);
        _carbsController.text = result.carbs.toStringAsFixed(1);
        _fatsController.text = result.fats.toStringAsFixed(1);
        _servingSizeController.text = result.servingSize.isNotEmpty ? result.servingSize : '1 serving';
        
        // Toggle on custom mode so they can edit it immediately
        _isCustomMode = true;
      });
    }
  }

  // ── Save ──────────────────────────────────────────────────────────────

  Future<void> _save() async {
    FoodModel food;

    if (_isCustomMode) {
      if (!(_formKey.currentState?.validate() ?? false)) return;
      food = FoodModel(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        calories: double.tryParse(_caloriesController.text) ?? 0,
        protein: double.tryParse(_proteinController.text) ?? 0,
        carbs: double.tryParse(_carbsController.text) ?? 0,
        fats: double.tryParse(_fatsController.text) ?? 0,
        servingSize: _servingSizeController.text.trim(),
      );
      
      // Save custom food to the repository for future use
      await ref.read(foodSearchProvider.notifier).addCustomFood(food);
    } else {
      if (_selectedFood == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a food item first.')),
        );
        return;
      }
      food = _selectedFood!;
    }

    final authState = ref.read(authProvider);
    final userId = authState.user?.id ?? 'demo_user_001';

    final meal = MealModel(
      id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      category: _selectedCategory,
      food: food,
      servings: _servings,
      loggedAt: DateTime.now(),
    );

    await ref.read(dailyNutritionProvider.notifier).logMeal(meal);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} added to $_selectedCategory!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  // ── Computed preview values ───────────────────────────────────────────

  double get _previewCalories {
    if (_isCustomMode) {
      return (double.tryParse(_caloriesController.text) ?? 0) * _servings;
    }
    return (_selectedFood?.calories ?? 0) * _servings;
  }

  double get _previewProtein {
    if (_isCustomMode) {
      return (double.tryParse(_proteinController.text) ?? 0) * _servings;
    }
    return (_selectedFood?.protein ?? 0) * _servings;
  }

  double get _previewCarbs {
    if (_isCustomMode) {
      return (double.tryParse(_carbsController.text) ?? 0) * _servings;
    }
    return (_selectedFood?.carbs ?? 0) * _servings;
  }

  double get _previewFats {
    if (_isCustomMode) {
      return (double.tryParse(_fatsController.text) ?? 0) * _servings;
    }
    return (_selectedFood?.fats ?? 0) * _servings;
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final nutritionState = ref.watch(dailyNutritionProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: IconThemeData(
          color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
        ),
        title: Text(
          'Add Meal',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Category selector ──────────────────────────────
              _SectionLabel('Category', isDark),
              const SizedBox(height: 8),
              _CategorySelector(
                categories: AppConstants.mealCategories,
                selected: _selectedCategory,
                isDark: isDark,
                onChanged: (c) => setState(() => _selectedCategory = c),
              ),

              const SizedBox(height: 24),

              // ── Mode toggle ────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: FitProButton.outlined(
                      label: 'Search Food',
                      icon: Icons.search_rounded,
                      isFullWidth: true,
                      height: 46,
                      onPressed: _openFoodSearch,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FitProButton.outlined(
                      label: 'Custom Food',
                      icon: Icons.edit_rounded,
                      isFullWidth: true,
                      height: 46,
                      onPressed: () =>
                          setState(() => _isCustomMode = !_isCustomMode),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Selected food display ──────────────────────────
              if (_selectedFood != null && !_isCustomMode) ...[
                _SelectedFoodCard(food: _selectedFood!, isDark: isDark),
                const SizedBox(height: 20),
              ],

              // ── Custom food form ───────────────────────────────
              if (_isCustomMode) ...[
                _SectionLabel('Custom Food Details', isDark),
                const SizedBox(height: 10),
                FitProTextField(
                  label: 'Food Name',
                  hint: 'e.g. Grilled Chicken',
                  controller: _nameController,
                  prefixIcon: Icons.restaurant_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FitProTextField(
                        label: 'Calories',
                        hint: '0',
                        controller: _caloriesController,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.local_fire_department_rounded,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Required' : null,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FitProTextField(
                        label: 'Serving Size',
                        hint: '100g',
                        controller: _servingSizeController,
                        prefixIcon: Icons.scale_rounded,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FitProTextField(
                        label: 'Protein (g)',
                        hint: '0',
                        controller: _proteinController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FitProTextField(
                        label: 'Carbs (g)',
                        hint: '0',
                        controller: _carbsController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FitProTextField(
                        label: 'Fats (g)',
                        hint: '0',
                        controller: _fatsController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // ── Servings slider ────────────────────────────────
              if (_selectedFood != null || _isCustomMode) ...[
                _SectionLabel('Servings', isDark),
                const SizedBox(height: 6),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      color: AppColors.primary,
                      onPressed: _servings > 0.5
                          ? () => setState(() => _servings -= 0.5)
                          : null,
                    ),
                    Expanded(
                      child: Slider(
                        value: _servings,
                        min: 0.5,
                        max: 10,
                        divisions: 19,
                        activeColor: AppColors.primary,
                        label: _servings.toStringAsFixed(1),
                        onChanged: (v) => setState(() => _servings = v),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      color: AppColors.primary,
                      onPressed: _servings < 10
                          ? () => setState(() => _servings += 0.5)
                          : null,
                    ),
                    SizedBox(
                      width: 42,
                      child: Text(
                        _servings.toStringAsFixed(1),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Preview ──────────────────────────────────────
                _NutritionPreview(
                  calories: _previewCalories,
                  protein: _previewProtein,
                  carbs: _previewCarbs,
                  fats: _previewFats,
                  isDark: isDark,
                ),

                const SizedBox(height: 28),
              ],

              // ── Save button ────────────────────────────────────
              FitProButton.primary(
                label: 'Save Meal',
                icon: Icons.check_rounded,
                isLoading: nutritionState.isLoading,
                onPressed: (_selectedFood != null || _isCustomMode)
                    ? _save
                    : null,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section label ───────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;

  const _SectionLabel(this.text, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color:
            isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
      ),
    );
  }
}

// ─── Category selector ───────────────────────────────────────────────────────

class _CategorySelector extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const _CategorySelector({
    required this.categories,
    required this.selected,
    required this.isDark,
    required this.onChanged,
  });

  IconData _icon(String cat) {
    switch (cat) {
      case 'Breakfast':
        return Icons.free_breakfast_rounded;
      case 'Lunch':
        return Icons.lunch_dining_rounded;
      case 'Dinner':
        return Icons.dinner_dining_rounded;
      case 'Snacks':
        return Icons.cookie_rounded;
      default:
        return Icons.restaurant_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final isSelected = cat == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_icon(cat),
                      size: 16,
                      color: isSelected ? AppColors.white : AppColors.primary),
                  const SizedBox(width: 6),
                  Text(cat),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => onChanged(cat),
              selectedColor: AppColors.primary,
              backgroundColor:
                  isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.grey100,
              labelStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppColors.white
                    : (isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.grey700 : AppColors.grey300),
              ),
              showCheckmark: false,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Selected food card ──────────────────────────────────────────────────────

class _SelectedFoodCard extends StatelessWidget {
  final FoodModel food;
  final bool isDark;

  const _SelectedFoodCard({required this.food, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.restaurant_rounded,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary,
                  ),
                ),
                Text(
                  '${food.servingSize} · ${food.calories.toInt()} kcal',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 24),
        ],
      ),
    );
  }
}

// ─── Nutrition preview ───────────────────────────────────────────────────────

class _NutritionPreview extends StatelessWidget {
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final bool isDark;

  const _NutritionPreview({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.grey700 : AppColors.grey200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutrition Preview',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.iosLabelPrimaryDark
                  : AppColors.iosLabelPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PreviewItem(
                label: 'Calories',
                value: '${calories.toInt()}',
                unit: 'kcal',
                color: AppColors.primary,
              ),
              _PreviewItem(
                label: 'Protein',
                value: protein.toStringAsFixed(1),
                unit: 'g',
                color: AppColors.protein,
              ),
              _PreviewItem(
                label: 'Carbs',
                value: carbs.toStringAsFixed(1),
                unit: 'g',
                color: AppColors.carbs,
              ),
              _PreviewItem(
                label: 'Fat',
                value: fats.toStringAsFixed(1),
                unit: 'g',
                color: AppColors.fat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _PreviewItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          unit,
          style: GoogleFonts.poppins(fontSize: 10, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.grey500,
          ),
        ),
      ],
    );
  }
}
