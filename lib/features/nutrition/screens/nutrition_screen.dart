import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/food_model.dart';
import 'package:fitpro/providers/nutrition_provider.dart';
import 'package:fitpro/routing/route_names.dart';

import 'package:fitpro/features/nutrition/widgets/macro_chart.dart';
import 'package:fitpro/features/nutrition/widgets/meal_card.dart';
import 'package:fitpro/features/nutrition/widgets/water_intake_widget.dart';

/// Main nutrition tab screen with iOS-style minimalist design.
class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dailyNutritionProvider.notifier).loadToday();
      ref.read(waterIntakeProvider.notifier).loadToday();
    });
  }

  Future<void> _refresh() async {
    await Future.wait([
      ref.read(dailyNutritionProvider.notifier).loadToday(),
      ref.read(waterIntakeProvider.notifier).loadToday(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final state = ref.watch(dailyNutritionProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ─── iOS Large Title Nav Bar ───────────────────────────
          CupertinoSliverNavigationBar(
            largeTitle: Text(
              'Nutrition',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            backgroundColor: isDark 
                ? AppColors.backgroundDark.withValues(alpha: 0.9)
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.pushNamed(RouteNames.nutritionHistory),
              child: Icon(
                CupertinoIcons.clock,
                color: isDark ? AppColors.grey400 : AppColors.grey600,
              ),
            ),
          ),

          // ─── Pull to Refresh ───────────────────────────────────
          CupertinoSliverRefreshControl(onRefresh: _refresh),

          // ─── Loading indicator ─────────────────────────────────
          if (state.isLoading && state.meals.isEmpty)
            const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator()),
            )
          else ...[
            // ─── Calorie summary card ────────────────────────────
            SliverToBoxAdapter(
              child: _IOSCalorieSummaryCard(state: state, isDark: isDark),
            ),

            // ─── Macro breakdown ─────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _IOSGroupedContainer(
                  isDark: isDark,
                  child: MacroChart(
                    protein: state.totalProtein,
                    carbs: state.totalCarbs,
                    fat: state.totalFats,
                    totalCalories: state.totalCalories,
                  ),
                ),
              ),
            ),

            // ─── Water intake ────────────────────────────────────
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: WaterIntakeWidget(),
              ),
            ),

            // ─── Meal sections ───────────────────────────────────
            for (final category in AppConstants.mealCategories)
              ..._buildMealSection(context, state, category, isDark),

            // ─── Daily totals ────────────────────────────────────
            SliverToBoxAdapter(
              child: _IOSDailyTotalsCard(state: state, isDark: isDark),
            ),

            // Bottom padding
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ],
      ),
    );
  }

  /// Builds a sliver-based section for a meal category.
  List<Widget> _buildMealSection(
    BuildContext context,
    DailyNutritionState state,
    String category,
    bool isDark,
  ) {
    final meals = state.mealsByCategory[category] ?? [];
    final catCalories = meals.fold<double>(0, (sum, m) => sum + m.totalCalories);

    return [
      // Section header
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 20, 16, 8),
          child: Row(
            children: [
              Text(
                category.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.grey500 : AppColors.grey600,
                  letterSpacing: -0.08,
                ),
              ),
              if (catCalories > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '${catCalories.toInt()} kcal',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? AppColors.grey600 : AppColors.grey500,
                  ),
                ),
              ],
              const Spacer(),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minSize: 0,
                onPressed: () => context.pushNamed(
                  RouteNames.addMeal,
                  extra: category,
                ),
                child: Icon(
                  CupertinoIcons.plus_circle,
                  color: AppColors.iosSystemBlue,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
      if (meals.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _IOSEmptyMealHint(
              category: category,
              onAdd: () => context.pushNamed(
                RouteNames.addMeal,
                extra: category,
              ),
              isDark: isDark,
            ),
          ),
        )
      else
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: meals.asMap().entries.map((entry) {
                final index = entry.key;
                final meal = entry.value;
                final isLast = index == meals.length - 1;
                return Column(
                  children: [
                    MealCard(
                      meal: meal,
                      onDelete: () => ref
                          .read(dailyNutritionProvider.notifier)
                          .deleteMeal(meal.id),
                    ),
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark ? AppColors.grey800 : AppColors.grey200,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
    ];
  }
}

// ─── iOS Calorie Summary Card ────────────────────────────────────────────────

class _IOSCalorieSummaryCard extends StatelessWidget {
  final DailyNutritionState state;
  final bool isDark;

  const _IOSCalorieSummaryCard({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final consumed = state.totalCalories;
    final goal = state.calorieGoal;
    final remaining = state.remainingCalories;
    final percent = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircularPercentIndicator(
            radius: 50,
            lineWidth: 8,
            percent: percent,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${consumed.toInt()}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.white : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  'kcal',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isDark ? AppColors.grey500 : AppColors.grey500,
                  ),
                ),
              ],
            ),
            progressColor: AppColors.iosSystemGreen,
            backgroundColor: AppColors.iosSystemGreen.withValues(alpha: 0.2),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
            animationDuration: 800,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Calories',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.white : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${consumed.toInt()} of ${goal.toInt()} kcal',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? AppColors.grey400 : AppColors.grey600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MiniStatIOS(label: 'Remaining', value: '${remaining.toInt()}', isDark: isDark),
                    const SizedBox(width: 20),
                    _MiniStatIOS(label: 'Goal', value: '${goal.toInt()}', isDark: isDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatIOS extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MiniStatIOS({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.white : AppColors.textPrimaryLight,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: isDark ? AppColors.grey500 : AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

// ─── iOS Grouped Container ───────────────────────────────────────────────────

class _IOSGroupedContainer extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _IOSGroupedContainer({required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

// ─── iOS Empty meal hint ─────────────────────────────────────────────────────

class _IOSEmptyMealHint extends StatelessWidget {
  final String category;
  final VoidCallback onAdd;
  final bool isDark;

  const _IOSEmptyMealHint({required this.category, required this.onAdd, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onAdd,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.plus,
                size: 18,
                color: isDark ? AppColors.grey500 : AppColors.grey500),
            const SizedBox(width: 8),
            Text(
              'Add $category',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.grey500 : AppColors.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── iOS Daily totals card ───────────────────────────────────────────────────

class _IOSDailyTotalsCard extends StatelessWidget {
  final DailyNutritionState state;
  final bool isDark;

  const _IOSDailyTotalsCard({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Summary',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 12),
            _MacroProgressRow(
              label: 'Protein',
              current: state.totalProtein,
              goal: state.calorieGoal * 0.30 / 4,
              color: AppColors.iosSystemBlue,
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _MacroProgressRow(
              label: 'Carbs',
              current: state.totalCarbs,
              goal: state.calorieGoal * 0.45 / 4,
              color: AppColors.iosSystemOrange,
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _MacroProgressRow(
              label: 'Fat',
              current: state.totalFats,
              goal: state.calorieGoal * 0.25 / 9,
              color: AppColors.iosSystemPink,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroProgressRow extends StatelessWidget {
  final String label;
  final double current;
  final double goal;
  final Color color;
  final bool isDark;

  const _MacroProgressRow({
    required this.label,
    required this.current,
    required this.goal,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final percent = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            Text(
              '${current.toStringAsFixed(0)}g / ${goal.toStringAsFixed(0)}g',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearPercentIndicator(
          lineHeight: 6,
          percent: percent,
          backgroundColor: isDark ? AppColors.grey800 : color.withValues(alpha: 0.12),
          progressColor: color,
          barRadius: const Radius.circular(4),
          padding: EdgeInsets.zero,
          animation: true,
          animationDuration: 500,
        ),
      ],
    );
  }
}
