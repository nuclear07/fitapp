import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';

/// Step counter – flat iOS style (parent provides card container).
class StepCounter extends StatefulWidget {
  const StepCounter({super.key});

  @override
  State<StepCounter> createState() => _StepCounterState();
}

class _StepCounterState extends State<StepCounter> {
  late int _steps;
  final int _goal = AppConstants.defaultDailyStepGoal;

  @override
  void initState() {
    super.initState();
    _steps = 2000 + Random().nextInt(6001);
  }

  double get _progress => (_steps / _goal).clamp(0.0, 1.0);
  double get _distanceKm => (_steps * 0.75) / 1000;
  int get _caloriesBurned => (_steps * 0.04).toInt();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Header
        Row(
          children: [
            Icon(CupertinoIcons.person_crop_circle,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Steps',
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
              'Today',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Circular indicator
        CircularPercentIndicator(
          radius: 50,
          lineWidth: 7,
          percent: _progress,
          animation: true,
          animationDuration: 900,
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: AppColors.primary,
          backgroundColor: isDark
              ? AppColors.iosFillTertiaryDark
              : AppColors.iosFillTertiary,
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _steps.formatted,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
              ),
              Text(
                '/ ${_goal.formatted}',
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
        const SizedBox(height: 14),

        // Stats row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _MiniStat(
              value: '$_caloriesBurned',
              unit: 'kcal',
              isDark: isDark,
            ),
            _MiniStat(
              value: _distanceKm.toStringAsFixed(1),
              unit: 'km',
              isDark: isDark,
            ),
            _MiniStat(
              value: '${(_progress * 100).toInt()}',
              unit: '%',
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String unit;
  final bool isDark;

  const _MiniStat({
    required this.value,
    required this.unit,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
              ),
              TextSpan(
                text: ' $unit',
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
      ],
    );
  }
}
