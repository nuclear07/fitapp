import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:fitpro/core/constants/color_constants.dart';

/// A line chart displaying weight history over time using [fl_chart].
///
/// Shows a gradient area beneath the line, data-point dots, a dashed
/// target-weight line, and rich tooltips on tap.
class WeightChart extends StatelessWidget {
  /// List of weight entries: each map must contain 'date' (DateTime) and 'weight' (double).
  final List<Map<String, dynamic>> weightHistory;

  /// Optional target weight rendered as a dashed horizontal line.
  final double? targetWeight;

  /// Chart height (defaults to 240).
  final double height;

  const WeightChart({
    super.key,
    required this.weightHistory,
    this.targetWeight,
    this.height = 240,
  });

  // ───────────────────────────────────────────────────────────────────────

  List<FlSpot> get _spots {
    final sorted = List<Map<String, dynamic>>.from(weightHistory)
      ..sort((a, b) =>
          (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    return sorted.asMap().entries.map((e) {
      final w = (e.value['weight'] as num).toDouble();
      return FlSpot(e.key.toDouble(), w);
    }).toList();
  }

  List<DateTime> get _dates {
    final sorted = List<Map<String, dynamic>>.from(weightHistory)
      ..sort((a, b) =>
          (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    return sorted.map((e) => e['date'] as DateTime).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spots = _spots;
    final dates = _dates;

    if (spots.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'No weight data yet',
            style: GoogleFonts.poppins(
              color: isDark
                   ? AppColors.iosLabelSecondaryDark
                   : AppColors.iosLabelSecondary,
            ),
          ),
        ),
      );
    }

    final weights = spots.map((s) => s.y).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b) - 2;
    final maxW = weights.reduce((a, b) => a > b ? a : b) + 2;

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: minW,
          maxY: maxW,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _interval(minW, maxW),
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark
                  ? AppColors.grey700.withValues(alpha: 0.3)
                  : AppColors.grey300.withValues(alpha: 0.5),
              strokeWidth: 0.8,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: _xLabelInterval(spots.length),
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= dates.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('dd/MM').format(dates[idx]),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: _interval(minW, maxW),
                getTitlesWidget: (value, meta) => Text(
                  value.toStringAsFixed(0),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary,
                  ),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => isDark
                   ? AppColors.iosGroupedBackgroundSecondaryDark
                   : AppColors.iosGroupedBackgroundSecondary,
              tooltipRoundedRadius: 8,
              getTooltipItems: (spots) => spots.map((s) {
                final idx = s.spotIndex;
                final date =
                    idx < dates.length ? DateFormat('MMM dd').format(dates[idx]) : '';
                return LineTooltipItem(
                  '${s.y.toStringAsFixed(1)} kg\n$date',
                  GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
            handleBuiltInTouches: true,
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (targetWeight != null)
                HorizontalLine(
                  y: targetWeight!,
                  color: AppColors.success.withValues(alpha: 0.7),
                  strokeWidth: 1.5,
                  dashArray: [8, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                    labelResolver: (_) => 'Goal ${targetWeight!.toStringAsFixed(0)} kg',
                  ),
                ),
            ],
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.primary,
                  strokeWidth: 2,
                  strokeColor: AppColors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.35),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  double _interval(double min, double max) {
    final range = max - min;
    if (range <= 5) return 1;
    if (range <= 15) return 2;
    if (range <= 30) return 5;
    return 10;
  }

  double _xLabelInterval(int count) {
    if (count <= 7) return 1;
    if (count <= 14) return 2;
    if (count <= 30) return 5;
    return (count / 6).ceilToDouble();
  }
}
