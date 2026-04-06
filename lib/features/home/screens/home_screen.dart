import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/providers/nutrition_provider.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/providers/progress_provider.dart';
import 'package:fitpro/providers/user_provider.dart';
import 'package:fitpro/routing/route_names.dart';

import 'package:fitpro/features/home/widgets/greeting_card.dart';
import 'package:fitpro/features/home/widgets/daily_quote.dart';
import 'package:fitpro/features/home/widgets/calorie_summary.dart';
import 'package:fitpro/features/home/widgets/water_tracker.dart';
import 'package:fitpro/features/home/widgets/step_counter.dart';
import 'package:fitpro/features/home/widgets/weekly_chart.dart';
import 'package:fitpro/features/home/widgets/bmi_card.dart';

/// Main home screen with a scrollable dashboard of fitness widgets.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger initial data loads after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dailyNutritionProvider.notifier).loadToday();
      ref.read(waterIntakeProvider.notifier).loadToday();
      ref.read(workoutHistoryProvider.notifier).loadHistory();
      ref.read(progressProvider.notifier).loadProgress();
      ref.read(userProfileProvider.notifier).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final history = ref.watch(workoutHistoryProvider);
    ref.watch(authProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // ── App Bar ─────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor:
                  isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
              elevation: 0,
              title: Text(
                'FitPro',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  foreground: Paint()
                    ..shader = AppColors.primaryGradient
                        .createShader(const Rect.fromLTWH(0, 0, 120, 40)),
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                  onPressed: () => context.pushNamed(RouteNames.notifications),
                ),
                const SizedBox(width: 4),
              ],
            ),

            // ── Body ────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // 1. Greeting card
                  const GreetingCard(),
                  const SizedBox(height: 16),

                  // 2. Daily motivational quote
                  const DailyQuote(),
                  const SizedBox(height: 16),

                  // 3. Calorie summary
                  const CalorieSummary(),
                  const SizedBox(height: 16),

                  // 4. Quick start workout button
                  FitProButton.primary(
                    label: 'Quick Start Workout',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.pushNamed(RouteNames.workouts),
                  ),
                  const SizedBox(height: 16),

                  // 5. Water intake tracker
                  const WaterTracker(),
                  const SizedBox(height: 16),

                  // 6. Step counter & BMI side by side (responsive)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 500) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Expanded(child: StepCounter()),
                            SizedBox(width: 16),
                            Expanded(child: BmiCard()),
                          ],
                        );
                      }
                      return Column(
                        children: const [
                          StepCounter(),
                          SizedBox(height: 16),
                          BmiCard(),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // 7. Weekly summary chart
                  const WeeklyChart(),
                  const SizedBox(height: 16),

                  // 8. Recent workout sessions
                  _SectionHeader(
                    title: 'Recent Workouts',
                    onSeeAll: () =>
                        context.pushNamed(RouteNames.workoutHistory),
                  ),
                  const SizedBox(height: 8),

                  if (history.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (history.sessions.isEmpty)
                    _EmptyWorkouts(
                      onStart: () =>
                          context.pushNamed(RouteNames.workouts),
                    )
                  else
                    ...history.sessions.take(5).map(
                          (session) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RecentSessionCard(session: session),
                          ),
                        ),

                  // Bottom spacing for nav bar
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    await Future.wait([
      ref.read(dailyNutritionProvider.notifier).loadToday(),
      ref.read(waterIntakeProvider.notifier).loadToday(),
      ref.read(workoutHistoryProvider.notifier).loadHistory(),
      ref.read(progressProvider.notifier).loadProgress(),
      ref.read(userProfileProvider.notifier).loadProfile(),
    ]);
  }
}

// ─── Section header ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const Spacer(),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text(
              'See All',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Empty state placeholder ────────────────────────────────────────────────

class _EmptyWorkouts extends StatelessWidget {
  final VoidCallback onStart;

  const _EmptyWorkouts({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center_rounded,
            size: 48,
            color: AppColors.grey400,
          ),
          const SizedBox(height: 12),
          Text(
            'No workouts yet',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start your first workout to see it here!',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.grey500,
            ),
          ),
          const SizedBox(height: 16),
          FitProButton.primary(
            label: 'Browse Workouts',
            isFullWidth: false,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

// ─── Recent session card ────────────────────────────────────────────────────

class _RecentSessionCard extends StatelessWidget {
  final dynamic session; // WorkoutSession

  const _RecentSessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Safe type handling with null checks
    final completedAt = session.completedAt is DateTime 
        ? session.completedAt as DateTime 
        : DateTime.now();
    final durationSeconds = session.durationSeconds is int 
        ? session.durationSeconds as int 
        : 0;
    final durationMin = (durationSeconds / 60).round();
    final caloriesBurned = session.caloriesBurned;
    final calories = caloriesBurned != null 
        ? (caloriesBurned is num ? caloriesBurned.toDouble() : 0.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: AppColors.accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workout Session',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  completedAt.timeAgo,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ),
          ),

          // Stats
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${calories.toInt()} kcal',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
              Text(
                durationMin.toTimeString,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.grey500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
