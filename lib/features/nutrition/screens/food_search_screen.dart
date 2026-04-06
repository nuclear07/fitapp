import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/food_model.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

/// Default food items shown when no search query and provider returns empty.
const List<FoodModel> _defaultFoods = [
  FoodModel(id: 'fd_001', name: 'Grilled Chicken Breast', calories: 165, protein: 31.0, carbs: 0.0, fats: 3.6, servingSize: '100g'),
  FoodModel(id: 'fd_002', name: 'Brown Rice', calories: 216, protein: 5.0, carbs: 45.0, fats: 1.8, servingSize: '1 cup (195g)'),
  FoodModel(id: 'fd_003', name: 'Banana', calories: 105, protein: 1.3, carbs: 27.0, fats: 0.4, servingSize: '1 medium'),
  FoodModel(id: 'fd_004', name: 'Greek Yogurt', calories: 100, protein: 17.0, carbs: 6.0, fats: 0.7, servingSize: '170g'),
  FoodModel(id: 'fd_005', name: 'Salmon Fillet', calories: 208, protein: 20.0, carbs: 0.0, fats: 13.0, servingSize: '100g'),
  FoodModel(id: 'fd_006', name: 'Scrambled Eggs', calories: 182, protein: 12.0, carbs: 2.0, fats: 14.0, servingSize: '2 eggs'),
  FoodModel(id: 'fd_007', name: 'Oatmeal', calories: 154, protein: 5.0, carbs: 27.0, fats: 2.6, servingSize: '1 cup'),
  FoodModel(id: 'fd_008', name: 'Almonds', calories: 164, protein: 6.0, carbs: 6.0, fats: 14.0, servingSize: '1 oz (28g)'),
  FoodModel(id: 'fd_009', name: 'Sweet Potato', calories: 103, protein: 2.0, carbs: 24.0, fats: 0.1, servingSize: '1 medium'),
  FoodModel(id: 'fd_010', name: 'Broccoli', calories: 55, protein: 3.7, carbs: 11.0, fats: 0.6, servingSize: '1 cup'),
  FoodModel(id: 'fd_011', name: 'Whey Protein Shake', calories: 120, protein: 24.0, carbs: 3.0, fats: 1.5, servingSize: '1 scoop'),
  FoodModel(id: 'fd_012', name: 'Avocado', calories: 240, protein: 3.0, carbs: 12.0, fats: 22.0, servingSize: '1 medium'),
  FoodModel(id: 'fd_013', name: 'Whole Wheat Bread', calories: 69, protein: 3.6, carbs: 12.0, fats: 1.1, servingSize: '1 slice'),
  FoodModel(id: 'fd_014', name: 'Peanut Butter', calories: 188, protein: 8.0, carbs: 6.0, fats: 16.0, servingSize: '2 tbsp'),
  FoodModel(id: 'fd_015', name: 'Apple', calories: 95, protein: 0.5, carbs: 25.0, fats: 0.3, servingSize: '1 medium'),
  FoodModel(id: 'fd_016', name: 'Cottage Cheese', calories: 163, protein: 28.0, carbs: 6.0, fats: 2.3, servingSize: '1 cup'),
  FoodModel(id: 'fd_017', name: 'Quinoa', calories: 222, protein: 8.0, carbs: 39.0, fats: 3.5, servingSize: '1 cup'),
  FoodModel(id: 'fd_018', name: 'Spinach Salad', calories: 23, protein: 2.9, carbs: 3.6, fats: 0.4, servingSize: '1 cup'),
  FoodModel(id: 'fd_019', name: 'Tuna (Canned)', calories: 116, protein: 26.0, carbs: 0.0, fats: 0.8, servingSize: '1 can'),
  FoodModel(id: 'fd_020', name: 'Mixed Berries', calories: 70, protein: 1.0, carbs: 17.0, fats: 0.5, servingSize: '1 cup'),
];

/// Food search screen with debounced search,
/// results list, barcode-scanner stub, and empty/loading states.
class FoodSearchScreen extends ConsumerStatefulWidget {
  /// If non-null, the selected food will be returned via `Navigator.pop`.
  final String? mealCategory;

  const FoodSearchScreen({super.key, this.mealCategory});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Load all foods initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(foodSearchProvider.notifier).loadAll();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (query.trim().isEmpty) {
        ref.read(foodSearchProvider.notifier).loadAll();
      } else {
        ref.read(foodSearchProvider.notifier).search(query.trim());
      }
    });
  }

  void _selectFood(FoodModel food) {
    Navigator.pop(context, food);
  }

  void _showBarcodeScannerDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            const Text('Barcode Scanner'),
          ],
        ),
        content: const Text(
          'Barcode scanning is coming soon! Stay tuned for updates.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final state = ref.watch(foodSearchProvider);
    final hasQuery = state.query.isNotEmpty;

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
          'Search Food',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            color: AppColors.primary,
            tooltip: 'Scan Barcode',
            onPressed: _showBarcodeScannerDialog,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              autofocus: true,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search for a food item...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: hasQuery
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(foodSearchProvider.notifier).loadAll();
                        },
                      )
                    : null,
                filled: true,
                fillColor:
                    isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.grey100,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────
          Expanded(
            child: state.isLoading && state.results.isEmpty
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primary),
                  )
                : _FoodResultsList(
                    // Use default foods if provider returns empty and no search query
                    foods: state.results.isNotEmpty 
                        ? state.results 
                        : (hasQuery ? [] : _defaultFoods),
                    onSelect: _selectFood,
                    isDark: isDark,
                    showEmptyMessage: hasQuery && state.results.isEmpty,
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Food Results List ───────────────────────────────────────────────────────

class _FoodResultsList extends StatelessWidget {
  final List<FoodModel> foods;
  final ValueChanged<FoodModel> onSelect;
  final bool isDark;
  final bool showEmptyMessage;

  const _FoodResultsList({
    required this.foods,
    required this.onSelect,
    required this.isDark,
    this.showEmptyMessage = false,
  });

  @override
  Widget build(BuildContext context) {
    if (showEmptyMessage && foods.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: isDark ? AppColors.grey600 : AppColors.grey400,
              ),
              const SizedBox(height: 16),
              Text(
                'No results found',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try a different search term or add a custom food.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final food = foods[index];

        return Material(
          color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
          borderRadius: BorderRadius.circular(14),
          elevation: isDark ? 0 : 1,
          shadowColor: AppColors.black.withValues(alpha: 0.05),
          child: InkWell(
            onTap: () => onSelect(food),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // ── Icon ──
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.restaurant_rounded,
                        color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),

                  // ── Info ──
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          food.servingSize,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.iosLabelSecondaryDark
                                : AppColors.iosLabelSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _MacroTag('P ${food.protein.toStringAsFixed(0)}g',
                                AppColors.protein),
                            const SizedBox(width: 6),
                            _MacroTag('C ${food.carbs.toStringAsFixed(0)}g',
                                AppColors.carbs),
                            const SizedBox(width: 6),
                            _MacroTag('F ${food.fats.toStringAsFixed(0)}g',
                                AppColors.fat),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Calories ──
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${food.calories.toInt()}',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'kcal',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MacroTag extends StatelessWidget {
  final String text;
  final Color color;

  const _MacroTag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
