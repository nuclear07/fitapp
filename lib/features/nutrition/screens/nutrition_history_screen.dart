import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/stat_card.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

import 'package:fitpro/features/nutrition/widgets/macro_chart.dart';

/// Nutrition history screen showing a weekly calorie bar chart,
/// average daily macros, and a scrollable list of past days.
class NutritionHistoryScreen extends ConsumerStatefulWidget {
  const NutritionHistoryScreen({super.key});

  @override
  ConsumerState<NutritionHistoryScreen> createState() =>
      _NutritionHistoryScreenState();
}

class _NutritionHistoryScreenState
    extends ConsumerState<NutritionHistoryScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Load nutrition history from provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(nutritionHistoryProvider.notifier).loadHistory(days: 7);
    });
  }

  List<_DaySummary> _buildWeekData(NutritionHistoryState historyState) {
    if (historyState.history.isEmpty) {
      // Generate placeholder data if no history
      final now = DateTime.now();
      return List.generate(7, (i) {
        final date = now.subtract(Duration(days: 6 - i));
        return _DaySummary(
          date: date,
          calories: 0,
          protein: 0,
          carbs: 0,
          fats: 0,
        );
      });
    }
    
    // Convert from provider data
    return historyState.history.map((d) => _DaySummary(
      date: d.date,
      calories: d.calories,
      protein: d.protein,
      carbs: d.carbs,
      fats: d.fats,
    )).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  double _avgCalories(List<_DaySummary> data) {
    if (data.isEmpty) return 0;
    final nonZero = data.where((d) => d.calories > 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.fold<double>(0, (s, d) => s + d.calories) / nonZero.length;
  }
  double _avgProtein(List<_DaySummary> data) {
    if (data.isEmpty) return 0;
    final nonZero = data.where((d) => d.protein > 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.fold<double>(0, (s, d) => s + d.protein) / nonZero.length;
  }
  double _avgCarbs(List<_DaySummary> data) {
    if (data.isEmpty) return 0;
    final nonZero = data.where((d) => d.carbs > 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.fold<double>(0, (s, d) => s + d.carbs) / nonZero.length;
  }
  double _avgFats(List<_DaySummary> data) {
    if (data.isEmpty) return 0;
    final nonZero = data.where((d) => d.fats > 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.fold<double>(0, (s, d) => s + d.fats) / nonZero.length;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
      ref.read(dailyNutritionProvider.notifier).loadForDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final historyState = ref.watch(nutritionHistoryProvider);
    final weekData = _buildWeekData(historyState);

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
          'Nutrition History',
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
            icon: const Icon(Icons.calendar_today_rounded),
            color: AppColors.primary,
            tooltip: 'Pick Date',
            onPressed: _pickDate,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: historyState.isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Weekly bar chart ────────────────────────────────────
          _SectionTitle('Weekly Overview', isDark),
          const SizedBox(height: 12),
          _WeeklyBarChart(data: weekData, isDark: isDark),

          const SizedBox(height: 28),

          // ── Average daily macros ───────────────────────────────
          _SectionTitle('Average Daily Macros', isDark),
          const SizedBox(height: 12),
          MacroChart(
            protein: _avgProtein(weekData),
            carbs: _avgCarbs(weekData),
            fat: _avgFats(weekData),
            totalCalories: _avgCalories(weekData),
            size: 160,
          ),

          const SizedBox(height: 28),

          // ── Stats row ──────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Avg Calories',
                  value: '${_avgCalories(weekData).toInt()}',
                  subtitle: 'kcal / day',
                  icon: Icons.local_fire_department_rounded,
                  iconBackgroundColor: AppColors.accent.withValues(alpha: 0.12),
                  isCompact: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Avg Protein',
                  value: '${_avgProtein(weekData).toInt()}g',
                  subtitle: 'per day',
                  icon: Icons.egg_rounded,
                  iconBackgroundColor:
                      AppColors.protein.withValues(alpha: 0.12),
                  isCompact: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // ── Past days list ─────────────────────────────────────
          _SectionTitle('Past 7 Days', isDark),
          const SizedBox(height: 12),
          ...List.generate(weekData.length, (i) {
            final day = weekData[weekData.length - 1 - i];
            return _DayTile(
              summary: day,
              isDark: isDark,
              onTap: () {
                ref
                    .read(dailyNutritionProvider.notifier)
                    .loadForDate(day.date);
                Navigator.pop(context);
              },
            );
          }),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─── Models ──────────────────────────────────────────────────────────────────

class _DaySummary {
  final DateTime date;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  const _DaySummary({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}

// ─── Section title ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  final bool isDark;

  const _SectionTitle(this.text, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color:
            isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
      ),
    );
  }
}

// ─── Weekly bar chart ────────────────────────────────────────────────────────

class _WeeklyBarChart extends StatelessWidget {
  final List<_DaySummary> data;
  final bool isDark;

  const _WeeklyBarChart({required this.data, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final maxCal = data.fold<double>(
            0, (m, d) => d.calories > m ? d.calories : m) *
        1.15;

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxCal,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toInt()} kcal',
                  GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    '${value.toInt()}',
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
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  final d = data[index].date;
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      days[d.weekday - 1],
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: d.isToday
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: d.isToday
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.iosLabelSecondaryDark
                                : AppColors.iosLabelSecondary),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxCal / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark
                  ? AppColors.grey800
                  : AppColors.grey200,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(data.length, (i) {
            final isToday = data[i].date.isToday;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[i].calories,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6)),
                  gradient: isToday
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.5),
                            AppColors.primary.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ─── Day tile ────────────────────────────────────────────────────────────────

class _DayTile extends StatelessWidget {
  final _DaySummary summary;
  final bool isDark;
  final VoidCallback? onTap;

  const _DayTile({
    required this.summary,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = summary.date.isToday;
    final isYesterday = summary.date.isYesterday;
    String dayLabel;
    if (isToday) {
      dayLabel = 'Today';
    } else if (isYesterday) {
      dayLabel = 'Yesterday';
    } else {
      dayLabel = summary.date.formatted;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Date badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isToday
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : (isDark
                            ? AppColors.grey800
                            : AppColors.grey100),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${summary.date.day}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isToday
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.iosLabelPrimaryDark
                                  : AppColors.iosLabelPrimary),
                        ),
                      ),
                      Text(
                        summary.date.dayName.substring(0, 3),
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'P ${summary.protein.toInt()}g · C ${summary.carbs.toInt()}g · F ${summary.fats.toInt()}g',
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

                // Calories
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${summary.calories.toInt()}',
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

                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppColors.grey600 : AppColors.grey400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
