import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

/// Water intake widget used inside the Nutrition screen's IOSGroupedCard.
class WaterIntakeWidget extends ConsumerWidget {
  const WaterIntakeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(waterIntakeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final glassesConsumed = state.glassesConsumed;
    final glassesGoal = state.glassesGoal;
    final progress = state.progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(CupertinoIcons.drop_fill,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Water Intake',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                  ),
                  Text(
                    '${state.currentMl.toInt()} / ${state.goalMl.toInt()} mL',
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
            // Add / Remove
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: glassesConsumed > 0
                  ? () => ref.read(waterIntakeProvider.notifier).removeGlass()
                  : null,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? AppColors.iosFillTertiaryDark
                      : AppColors.iosFillTertiary,
                ),
                child: Icon(CupertinoIcons.minus,
                    size: 16,
                    color: isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary),
              ),
            ),
            const SizedBox(width: 8),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () =>
                  ref.read(waterIntakeProvider.notifier).addGlass(),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: const Icon(CupertinoIcons.add,
                    size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Progress bar
        LinearPercentIndicator(
          lineHeight: 6,
          percent: progress.clamp(0.0, 1.0),
          backgroundColor: isDark
              ? AppColors.iosFillTertiaryDark
              : AppColors.iosFillTertiary,
          progressColor: AppColors.primary,
          barRadius: const Radius.circular(3),
          padding: EdgeInsets.zero,
          animation: true,
          animationDuration: 600,
          animateFromLastPercent: true,
        ),
        const SizedBox(height: 12),

        // Glass icons
        SizedBox(
          height: 28,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              glassesGoal.clamp(0, 10),
              (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  CupertinoIcons.drop_fill,
                  size: 18,
                  color: i < glassesConsumed
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.iosFillTertiaryDark
                          : AppColors.grey300),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Status
        Center(
          child: Text(
            progress >= 1.0
                ? '🎉 Goal reached!'
                : '$glassesConsumed of $glassesGoal glasses',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: progress >= 1.0
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
