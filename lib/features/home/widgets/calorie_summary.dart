
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

/// Calorie summary – flat iOS style (parent provides the card container).
class CalorieSummary extends ConsumerWidget {
  const CalorieSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nutrition = ref.watch(dailyNutritionProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final consumed = nutrition.totalCalories;
    final goal = nutrition.calorieGoal;
    final remaining = nutrition.remainingCalories;
    final progress = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;

    final protein = nutrition.totalProtein;
    final carbs = nutrition.totalCarbs;
    final fats = nutrition.totalFats;

    return Column(
      children: [
        // Ring + stats
        Row(
          children: [
            CircularPercentIndicator(
              radius: 48,
              lineWidth: 6,
              percent: progress,
              animation: true,
              animationDuration: 800,
              animateFromLastPercent: true,
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: AppColors.primary,
              backgroundColor: isDark
                  ? AppColors.iosFillTertiaryDark
                  : AppColors.iosFillTertiary,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    consumed.toInt().toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatRow(
                    label: 'Goal',
                    value: '${goal.toInt()} kcal',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _StatRow(
                    label: 'Consumed',
                    value: '${consumed.toInt()} kcal',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _StatRow(
                    label: 'Remaining',
                    value: '${remaining.toInt()} kcal',
                    isDark: isDark,
                    valueColor: remaining > 0
                        ? AppColors.primary
                        : AppColors.iosSystemRed,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Macro chips
        Row(
          children: [
            _MacroChip(
              label: 'Protein',
              value: '${protein.toInt()}g',
              isDark: isDark,
            ),
            const SizedBox(width: 8),
            _MacroChip(
              label: 'Carbs',
              value: '${carbs.toInt()}g',
              isDark: isDark,
            ),
            const SizedBox(width: 8),
            _MacroChip(
              label: 'Fat',
              value: '${fats.toInt()}g',
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final Color? valueColor;

  const _StatRow({
    required this.label,
    required this.value,
    required this.isDark,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ??
                (isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary),
          ),
        ),
      ],
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.iosFillTertiaryDark
              : AppColors.iosFillTertiary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
