import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/helpers.dart';
import 'package:fitpro/providers/user_provider.dart';

/// BMI display card – flat iOS style (parent provides card container).
class BmiCard extends ConsumerWidget {
  const BmiCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final user = profile.user;
    final weight = user?.weight ?? 70;
    final height = user?.height ?? 170;

    final bmi = profile.bmi ?? Helpers.calculateBMI(weight, height);
    final category = profile.bmiCategory ?? Helpers.getBMICategory(bmi);
    final categoryColor = _colorForCategory(category);

    return Column(
      children: [
        // Header
        Row(
          children: [
            Icon(CupertinoIcons.heart_fill,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'BMI',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // BMI Value
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              bmi.toStringAsFixed(1),
              style: GoogleFonts.poppins(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: categoryColor,
                height: 1,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: categoryColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // BMI scale bar
        _BmiScaleBar(bmi: bmi, isDark: isDark),
        const SizedBox(height: 16),

        // Height & Weight
        Row(
          children: [
            _BodyStat(
              label: 'Height',
              value: '${height.toStringAsFixed(0)} cm',
              isDark: isDark,
            ),
            const SizedBox(width: 10),
            _BodyStat(
              label: 'Weight',
              value: '${weight.toStringAsFixed(1)} kg',
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }

  Color _colorForCategory(String category) {
    switch (category) {
      case 'Underweight':
        return AppColors.iosSystemBlue;
      case 'Normal':
        return AppColors.iosSystemGreen;
      case 'Overweight':
        return AppColors.iosSystemOrange;
      case 'Obese':
        return AppColors.iosSystemRed;
      default:
        return AppColors.grey500;
    }
  }
}

class _BmiScaleBar extends StatelessWidget {
  final double bmi;
  final bool isDark;

  const _BmiScaleBar({required this.bmi, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final clamped = bmi.clamp(15.0, 40.0);
    final fraction = (clamped - 15) / 25;

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  colors: [
                    AppColors.iosSystemBlue,
                    AppColors.iosSystemGreen,
                    AppColors.iosSystemOrange,
                    AppColors.iosSystemRed,
                  ],
                  stops: const [0.0, 0.35, 0.65, 1.0],
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final pos = fraction * constraints.maxWidth;
                return Container(
                  margin: EdgeInsets.only(
                      left: pos.clamp(0, constraints.maxWidth - 10)),
                  width: 10,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white : Colors.white,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                        color: isDark ? AppColors.grey600 : AppColors.grey400,
                        width: 1.5),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _scaleLabel('15'),
            _scaleLabel('18.5'),
            _scaleLabel('25'),
            _scaleLabel('30'),
            _scaleLabel('40'),
          ],
        ),
      ],
    );
  }

  Widget _scaleLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 9,
        color: isDark
            ? AppColors.iosLabelSecondaryDark
            : AppColors.iosLabelSecondary,
      ),
    );
  }
}

class _BodyStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _BodyStat({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.iosFillTertiaryDark
              : AppColors.iosFillTertiary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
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
