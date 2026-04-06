import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';

/// A pie chart showing the macro distribution (Protein / Carbs / Fat).
///
/// Center text displays total calories. A legend below shows gram values.
class MacroChart extends StatelessWidget {
  final double protein;
  final double carbs;
  final double fat;
  final double totalCalories;

  /// Optional diameter override – defaults to 180.
  final double size;

  const MacroChart({
    super.key,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.totalCalories,
    this.size = 180,
  });

  bool get _hasData => protein + carbs + fat > 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: size * 0.28,
                  startDegreeOffset: -90,
                  sections: _sections(),
                  borderData: FlBorderData(show: false),
                ),
              ),
              // Center label
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${totalCalories.toInt()}',
                    style: GoogleFonts.poppins(
                      fontSize: size * 0.12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: GoogleFonts.poppins(
                      fontSize: size * 0.07,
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
        const SizedBox(height: 16),
        // ── Legend ──────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _LegendItem(
              color: AppColors.protein,
              label: 'Protein',
              value: '${protein.toStringAsFixed(1)}g',
            ),
            _LegendItem(
              color: AppColors.carbs,
              label: 'Carbs',
              value: '${carbs.toStringAsFixed(1)}g',
            ),
            _LegendItem(
              color: AppColors.fat,
              label: 'Fat',
              value: '${fat.toStringAsFixed(1)}g',
            ),
          ],
        ),
      ],
    );
  }

  List<PieChartSectionData> _sections() {
    if (!_hasData) {
      return [
        PieChartSectionData(
          value: 1,
          color: AppColors.grey300,
          radius: size * 0.18,
          showTitle: false,
        ),
      ];
    }

    final total = protein + carbs + fat;

    return [
      PieChartSectionData(
        value: protein,
        color: AppColors.protein,
        radius: size * 0.18,
        title: '${(protein / total * 100).toInt()}%',
        titleStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.55,
      ),
      PieChartSectionData(
        value: carbs,
        color: AppColors.carbs,
        radius: size * 0.18,
        title: '${(carbs / total * 100).toInt()}%',
        titleStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.55,
      ),
      PieChartSectionData(
        value: fat,
        color: AppColors.fat,
        radius: size * 0.18,
        title: '${(fat / total * 100).toInt()}%',
        titleStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.55,
      ),
    ];
  }
}

// ─── Legend item ──────────────────────────────────────────────────────────────

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
      ],
    );
  }
}
