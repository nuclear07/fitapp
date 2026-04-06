import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

/// Water intake tracker – flat iOS style (parent provides the card container).
class WaterTracker extends ConsumerWidget {
  const WaterTracker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final water = ref.watch(waterIntakeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final currentMl = water.currentMl;
    final goalMl = water.goalMl;
    final progress = water.progress;
    final glasses = water.glassesConsumed;
    final glassGoal = water.glassesGoal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(CupertinoIcons.drop_fill,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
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
            const Spacer(),
            Text(
              '$glasses / $glassGoal glasses',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Amount display
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${currentMl.toInt()}',
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '/ ${goalMl.toInt()} ml',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Progress bar
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: 6,
          percent: progress,
          animation: true,
          animationDuration: 600,
          animateFromLastPercent: true,
          barRadius: const Radius.circular(3),
          progressColor: AppColors.primary,
          backgroundColor: isDark
              ? AppColors.iosFillTertiaryDark
              : AppColors.iosFillTertiary,
        ),
        const SizedBox(height: 6),

        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${(progress * 100).toInt()}%',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Glass icons
        SizedBox(
          height: 28,
          child: Row(
            children: List.generate(
              glassGoal.clamp(0, 10),
              (index) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Icon(
                    CupertinoIcons.drop_fill,
                    size: 16,
                    color: index < glasses
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.iosFillTertiaryDark
                            : AppColors.grey300),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Add / Remove buttons
        Row(
          children: [
            Expanded(
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: isDark
                    ? AppColors.iosFillTertiaryDark
                    : AppColors.iosFillTertiary,
                borderRadius: BorderRadius.circular(10),
                onPressed: () =>
                    ref.read(waterIntakeProvider.notifier).removeGlass(),
                child: Text(
                  '–250 ml',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
                onPressed: () =>
                    ref.read(waterIntakeProvider.notifier).addGlass(),
                child: Text(
                  '+250 ml',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
