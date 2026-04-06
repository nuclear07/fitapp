import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/utils/helpers.dart';
import 'package:fitpro/core/widgets/empty_state_widget.dart';
import 'package:fitpro/core/widgets/shimmer_loader.dart';
import 'package:fitpro/core/widgets/stat_card.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/providers/workout_provider.dart';

/// Workout history screen showing completed workout sessions, stats summary,
/// a list / calendar toggle, and date-range filtering.
class WorkoutHistoryScreen extends ConsumerStatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  ConsumerState<WorkoutHistoryScreen> createState() =>
      _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends ConsumerState<WorkoutHistoryScreen> {
  bool _isCalendarView = false;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workoutHistoryProvider.notifier).loadHistory();
    });
  }

  List<WorkoutSession> get _filteredSessions {
    final sessions = ref.read(workoutHistoryProvider).sessions;
    if (_dateRange == null) return sessions;
    return sessions.where((s) {
      return !s.completedAt.isBefore(_dateRange!.start) &&
          !s.completedAt.isAfter(
              _dateRange!.end.add(const Duration(days: 1)));
    }).toList();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      initialDateRange: _dateRange,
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
    if (picked != null) setState(() => _dateRange = picked);
  }

  // ── Stats helpers ───────────────────────────────────────────────────

  int get _totalWorkouts => _filteredSessions.length;

  double get _totalCalories =>
      _filteredSessions.fold<double>(0, (s, e) => s + e.caloriesBurned);

  int get _streak {
    final dates =
        _filteredSessions.map((s) => s.completedAt).toList();
    return Helpers.calculateStreak(dates);
  }

  // ── Calendar helpers ────────────────────────────────────────────────

  Set<DateTime> get _workoutDates {
    return _filteredSessions
        .map((s) => DateTime(
            s.completedAt.year, s.completedAt.month, s.completedAt.day))
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final historyState = ref.watch(workoutHistoryProvider);
    final sessions = _filteredSessions;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color:
                  isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Workout History',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          // View toggle
          IconButton(
            icon: Icon(
              _isCalendarView
                  ? Icons.list_rounded
                  : Icons.calendar_month_rounded,
              color:
                  isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
            ),
            tooltip: _isCalendarView ? 'List view' : 'Calendar view',
            onPressed: () =>
                setState(() => _isCalendarView = !_isCalendarView),
          ),
          // Date filter
          IconButton(
            icon: Icon(
              Icons.filter_alt_outlined,
              color: _dateRange != null
                  ? AppColors.primary
                  : (isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary),
            ),
            tooltip: 'Filter by date',
            onPressed: _pickDateRange,
          ),
        ],
      ),
      body: historyState.isLoading
          ? const ShimmerList(itemCount: 5, itemHeight: 80)
          : sessions.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.history_rounded,
                  title: 'No history yet',
                  subtitle:
                      'Complete a workout session and it will appear here.',
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () =>
                      ref.read(workoutHistoryProvider.notifier).loadHistory(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      // ── Stats summary row ─────────────────────────
                      _StatsSummary(
                        totalWorkouts: _totalWorkouts,
                        totalCalories: _totalCalories,
                        streak: _streak,
                      ),
                      const SizedBox(height: 16),

                      // Date range indicator
                      if (_dateRange != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Icon(Icons.date_range_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                '${DateFormat('MMM dd').format(_dateRange!.start)} – ${DateFormat('MMM dd, yyyy').format(_dateRange!.end)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _dateRange = null),
                                child: Text(
                                  'Clear',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // ── Calendar or list ──────────────────────────
                      if (_isCalendarView)
                        _CalendarView(
                          workoutDates: _workoutDates,
                          isDark: isDark,
                        )
                      else
                        ...sessions.map(
                          (session) => _HistoryTile(
                            session: session,
                            workouts:
                                ref.read(workoutListProvider).workouts,
                            isDark: isDark,
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StatsSummary extends StatelessWidget {
  final int totalWorkouts;
  final double totalCalories;
  final int streak;

  const _StatsSummary({
    required this.totalWorkouts,
    required this.totalCalories,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Total',
            value: '$totalWorkouts',
            icon: Icons.fitness_center_rounded,
            isCompact: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            title: 'Calories',
            value: totalCalories.toCalorieString,
            icon: Icons.local_fire_department_outlined,
            isCompact: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            title: 'Streak',
            value: '${streak}d',
            icon: Icons.whatshot_rounded,
            iconBackgroundColor: AppColors.accent.withValues(alpha: 0.12),
            isCompact: true,
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final WorkoutSession session;
  final List<WorkoutModel> workouts;
  final bool isDark;

  const _HistoryTile({
    required this.session,
    required this.workouts,
    required this.isDark,
  });

  String get _workoutName {
    final match = workouts.cast<WorkoutModel?>().firstWhere(
          (w) => w!.id == session.workoutId,
          orElse: () => null,
        );
    return match?.name ?? 'Workout';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.fitness_center_rounded,
              size: 22, color: AppColors.white),
        ),
        title: Text(
          _workoutName,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        subtitle: Text(
          session.completedAt.formatted,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Helpers.formatTimer(session.durationSeconds),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            Text(
              session.caloriesBurned.toCalorieString,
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

// ── Simple calendar month view ───────────────────────────────────────────

class _CalendarView extends StatelessWidget {
  final Set<DateTime> workoutDates;
  final bool isDark;

  const _CalendarView({required this.workoutDates, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final startWeekday = firstDay.weekday % 7; // 0 = Sun

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month label
        Text(
          DateFormat('MMMM yyyy').format(now),
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        const SizedBox(height: 12),

        // Day-of-week headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (d) => SizedBox(
                  width: 36,
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),

        // Day cells
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemCount: startWeekday + daysInMonth,
          itemBuilder: (_, index) {
            if (index < startWeekday) return const SizedBox.shrink();
            final day = index - startWeekday + 1;
            final date = DateTime(now.year, now.month, day);
            final hasWorkout = workoutDates.contains(date);
            final isToday = date.isToday;

            return Container(
              decoration: BoxDecoration(
                color: hasWorkout
                    ? AppColors.primary
                    : (isToday
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
                border: isToday && !hasWorkout
                    ? Border.all(color: AppColors.primary, width: 1.5)
                    : null,
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight:
                        hasWorkout ? FontWeight.w700 : FontWeight.w500,
                    color: hasWorkout
                        ? AppColors.white
                        : (isDark
                            ? AppColors.iosLabelPrimaryDark
                            : AppColors.iosLabelPrimary),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
