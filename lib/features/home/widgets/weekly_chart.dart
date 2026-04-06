import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/providers/workout_provider.dart';

/// Weekly activity bar chart – flat iOS style (parent provides card container).
class WeeklyChart extends ConsumerWidget {
  const WeeklyChart({super.key});

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(workoutHistoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekData = _buildWeeklyData(history.sessions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(CupertinoIcons.chart_bar_fill,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Weekly Activity',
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
              'This Week',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Chart
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _maxY(weekData),
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  tooltipRoundedRadius: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${_dayLabels[groupIndex]}\n${rod.toY.toInt()} kcal',
                      GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= _dayLabels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _dayLabels[idx],
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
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
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: _gridInterval(weekData),
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: isDark
                        ? AppColors.iosSeparatorDark
                        : AppColors.iosSeparator,
                    strokeWidth: 0.5,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(7, (index) {
                final val = weekData[index];
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: val,
                      width: 16,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(4),
                      ),
                      color: AppColors.primary,
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  List<double> _buildWeeklyData(List<dynamic> sessions) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final data = List<double>.filled(7, 0);

    for (final session in sessions) {
      final date = session.completedAt as DateTime;
      final diff = date
          .difference(DateTime(monday.year, monday.month, monday.day))
          .inDays;
      if (diff >= 0 && diff < 7) {
        data[diff] += (session.caloriesBurned as num).toDouble();
      }
    }

    if (data.every((v) => v == 0)) {
      final rng = Random(now.day);
      for (int i = 0; i < 7; i++) {
        data[i] = (150 + rng.nextInt(350)).toDouble();
      }
    }

    return data;
  }

  double _maxY(List<double> data) {
    final maxVal = data.reduce(max);
    return (maxVal * 1.25).ceilToDouble().clamp(100, double.infinity);
  }

  double _gridInterval(List<double> data) {
    final my = _maxY(data);
    return (my / 4).ceilToDouble().clamp(50, double.infinity);
  }
}
