import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/ios_widgets.dart';
import 'package:fitpro/models/progress_model.dart';
import 'package:fitpro/providers/progress_provider.dart';
import 'package:fitpro/providers/user_provider.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/features/progress/screens/photo_comparison_screen.dart';
import 'package:fitpro/features/progress/widgets/weight_chart.dart';
import 'package:fitpro/features/progress/widgets/achievement_badge.dart';

/// Progress tab – iOS-style minimalist redesign.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  bool _measurementsExpanded = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(progressProvider.notifier).loadProgress();
      ref.read(achievementProvider.notifier).loadAchievements();
      ref.read(workoutHistoryProvider.notifier).loadHistory();
    });
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      ref.read(progressProvider.notifier).loadProgress(),
      ref.read(achievementProvider.notifier).loadAchievements(),
      ref.read(workoutHistoryProvider.notifier).loadHistory(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final progressState = ref.watch(progressProvider);
    final achievementState = ref.watch(achievementProvider);
    final workoutHistory = ref.watch(workoutHistoryProvider);
    final userState = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.iosGroupedBackgroundDark
          : AppColors.iosGroupedBackground,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics()),
          slivers: [
            // ── iOS Large-Title Nav Bar ─────────────────────────────
            CupertinoSliverNavigationBar(
              largeTitle: Text(
                'Progress',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
              backgroundColor: isDark
                  ? AppColors.iosGroupedBackgroundDark.withValues(alpha: 0.9)
                  : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
              border: null,
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => context.pushNamed(RouteNames.achievements),
                child: Icon(
                  CupertinoIcons.rosette,
                  color: AppColors.primary,
                ),
              ),
            ),

            if (progressState.isLoading && progressState.entries.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator()),
              )
            else
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // ── Weight stats row ───────────────────────────
                    IOSSectionHeader('Weight', isDark: isDark),
                    _buildWeightStatsCard(
                        progressState, userState, isDark, context),
                    const SizedBox(height: 16),

                    // ── Weight chart ───────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: IOSGroupedCard(
                        isDark: isDark,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: WeightChart(
                              weightHistory: progressState.weightHistory,
                              targetWeight: _getTargetWeight(userState),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Workout stats ──────────────────────────────
                    IOSSectionHeader('Workout Stats', isDark: isDark),
                    IOSGroupedCard(
                      isDark: isDark,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              IOSStatCell(
                                value:
                                    '${workoutHistory.sessions.length}',
                                label: 'Sessions',
                                isDark: isDark,
                              ),
                              IOSStatDivider(isDark: isDark),
                              IOSStatCell(
                                value:
                                    '${workoutHistory.stats['streak'] ?? 0}',
                                label: 'Day Streak',
                                isDark: isDark,
                              ),
                              IOSStatDivider(isDark: isDark),
                              IOSStatCell(
                                value: _formatHours(workoutHistory),
                                label: 'Hours',
                                isDark: isDark,
                              ),
                              IOSStatDivider(isDark: isDark),
                              IOSStatCell(
                                value:
                                    _formatCalories(workoutHistory),
                                label: 'Calories',
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Body measurements ──────────────────────────
                    _buildMeasurementsSection(progressState, isDark, context),
                    const SizedBox(height: 20),

                    // ── Achievements preview ───────────────────────
                    _buildAchievementsSection(
                        achievementState, isDark, context),
                    const SizedBox(height: 20),

                    // ── Recent Activity Logs ────────────────────────
                    _buildActivityLogs(progressState, workoutHistory, isDark),
                    const SizedBox(height: 20),

                    // ── Before / After photos ──────────────────────
                    IOSSectionHeader('Before & After', isDark: isDark),
                    IOSGroupedCard(
                      isDark: isDark,
                      children: [
                        IOSNavRow(
                          icon: CupertinoIcons.photo_on_rectangle,
                          iconColor: AppColors.primary,
                          title: 'Photo Comparison',
                          isDark: isDark,
                          onTap: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const PhotoComparisonScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Export ────────────────────────────────────
                    IOSSectionHeader('Reports', isDark: isDark),
                    IOSGroupedCard(
                      isDark: isDark,
                      children: [
                        IOSNavRow(
                          icon: CupertinoIcons.arrow_down_doc_fill,
                          iconColor: AppColors.iosSystemGreen,
                          title: 'Export Progress Report',
                          isDark: isDark,
                          showChevron: false,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'PDF export coming soon!',
                                  style: GoogleFonts.poppins(),
                                ),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Weight stats strip ────────────────────────────────────────────

  Widget _buildWeightStatsCard(
    ProgressState state,
    UserProfileState userState,
    bool isDark,
    BuildContext context,
  ) {
    final currentWeight = state.currentWeight ?? userState.user?.weight;
    final change = state.weightChange;
    final target = _getTargetWeight(userState);

    return IOSGroupedCard(
      isDark: isDark,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              IOSStatCell(
                value: currentWeight != null
                    ? '${currentWeight.toStringAsFixed(1)}'
                    : '--',
                label: 'Current kg',
                isDark: isDark,
              ),
              IOSStatDivider(isDark: isDark),
              IOSStatCell(
                value: change != null
                    ? '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}'
                    : '--',
                label: '30d Change',
                isDark: isDark,
              ),
              IOSStatDivider(isDark: isDark),
              IOSStatCell(
                value: target != null
                    ? '${target.toStringAsFixed(0)}'
                    : '--',
                label: 'Goal kg',
                isDark: isDark,
              ),
            ],
          ),
        ),
        IOSInsetDivider(isDark: isDark, leftInset: 16),
        IOSNavRow(
          icon: CupertinoIcons.plus_circle_fill,
          iconColor: AppColors.primary,
          title: 'Log Weight',
          isDark: isDark,
          onTap: () => context.pushNamed(RouteNames.addProgress),
        ),
      ],
    );
  }

  // ─── Measurements section ──────────────────────────────────────────

  Widget _buildMeasurementsSection(
    ProgressState state,
    bool isDark,
    BuildContext context,
  ) {
    final measurements = state.latestMeasurements ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IOSSectionHeader('Body Measurements', isDark: isDark),
        IOSGroupedCard(
          isDark: isDark,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () =>
                  setState(() => _measurementsExpanded = !_measurementsExpanded),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(CupertinoIcons.person_crop_square_fill,
                          color: Colors.white, size: 17),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        measurements.isEmpty
                            ? 'No measurements recorded'
                            : '${measurements.length} measurements',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _measurementsExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        CupertinoIcons.chevron_down,
                        size: 14,
                        color:
                            isDark ? AppColors.grey600 : AppColors.grey400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: measurements.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        'Log your first measurements to track progress.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        IOSInsetDivider(isDark: isDark, leftInset: 16),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: measurements.entries.map((e) {
                              return _MeasurementChip(
                                label: e.key.capitalize,
                                value: '${e.value.toStringAsFixed(1)} cm',
                                isDark: isDark,
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
              crossFadeState: _measurementsExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Achievements preview ──────────────────────────────────────────

  Widget _buildAchievementsSection(
    AchievementState state,
    bool isDark,
    BuildContext context,
  ) {
    final badges = state.all.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 6),
          child: Row(
            children: [
              Text(
                'ACHIEVEMENTS',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.08,
                  color: isDark ? AppColors.grey500 : AppColors.grey600,
                ),
              ),
              const Spacer(),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => context.pushNamed(RouteNames.achievements),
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
          ),
        ),
        IOSGroupedCard(
          isDark: isDark,
          children: badges.isEmpty
              ? [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Complete workouts to earn badges!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                    ),
                  ),
                ]
              : [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: badges
                          .map((a) => AchievementBadge(
                                achievement: a,
                                progress: a.isUnlocked ? 1.0 : 0.4,
                              ))
                          .toList(),
                    ),
                  ),
                ],
        ),
      ],
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────

  double? _getTargetWeight(UserProfileState userState) {
    final goal = userState.user?.fitnessGoal;
    final weight = userState.user?.weight;
    if (weight == null) return null;
    if (goal == 'Lose Weight') return weight - 5;
    if (goal == 'Gain Weight') return weight + 5;
    return weight;
  }

  // ─── Activity logs section ────────────────────────────────────────
  Widget _buildActivityLogs(
    ProgressState progressState,
    WorkoutHistoryState workoutHistory,
    bool isDark,
  ) {
    final entries = progressState.entries.take(10).toList();
    final sessions = workoutHistory.sessions.take(5).toList();

    if (entries.isEmpty && sessions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IOSSectionHeader('Recent Activity', isDark: isDark),
          IOSGroupedCard(
            isDark: isDark,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No activity logged yet.\nTap + to add your first entry!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IOSSectionHeader('Recent Activity', isDark: isDark),
        IOSGroupedCard(
          isDark: isDark,
          children: [
            // ── Progress entries ──
            for (int i = 0; i < entries.length; i++) ...[
              if (i > 0) IOSInsetDivider(isDark: isDark),
              _ActivityLogTile(entry: entries[i], isDark: isDark),
            ],
            // ── Workout sessions ──
            if (sessions.isNotEmpty && entries.isNotEmpty)
              IOSInsetDivider(isDark: isDark),
            for (int i = 0; i < sessions.length; i++) ...[
              if (i > 0) IOSInsetDivider(isDark: isDark),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(CupertinoIcons.flame_fill,
                          size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sessions[i].workoutName,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.iosLabelPrimaryDark
                                  : AppColors.iosLabelPrimary,
                            ),
                          ),
                          Text(
                            '${sessions[i].caloriesBurned.toStringAsFixed(0)} cal · ${(sessions[i].durationSeconds / 60).ceil()} min',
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
                    Text(
                      _formatLogDate(sessions[i].completedAt),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.iosLabelTertiaryDark
                            : AppColors.iosLabelTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _formatLogDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}';
  }

  String _formatCalories(WorkoutHistoryState s) {
    final cal = s.sessions
        .fold<double>(0, (sum, session) => sum + session.caloriesBurned)
        .toInt();
    return cal >= 1000 ? '${(cal / 1000).toStringAsFixed(1)}k' : '$cal';
  }

  String _formatHours(WorkoutHistoryState s) {
    final totalSec =
        s.sessions.fold<int>(0, (sum, session) => sum + session.durationSeconds);
    return (totalSec / 3600).toStringAsFixed(1);
  }
}

// ─── Measurement chip ─────────────────────────────────────────────────────────

class _MeasurementChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MeasurementChip({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.iosFillTertiaryDark
            : AppColors.iosFillTertiary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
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
    );
  }
}

// ─── Activity log tile ────────────────────────────────────────────────────────

class _ActivityLogTile extends StatelessWidget {
  final ProgressModel entry;
  final bool isDark;

  const _ActivityLogTile({required this.entry, required this.isDark});

  @override
  Widget build(BuildContext context) {
    // Build a summary string from the entry
    final parts = <String>[];
    if (entry.weight != null) parts.add('Weight: ${entry.weight!.toStringAsFixed(1)} kg');
    if (entry.bodyFatPercentage != null)
      parts.add('Body Fat: ${entry.bodyFatPercentage!.toStringAsFixed(1)}%');
    if (entry.caloriesBurned != null)
      parts.add('Burned: ${entry.caloriesBurned!.toStringAsFixed(0)} cal');
    if (entry.stepsCount != null) parts.add('Steps: ${entry.stepsCount}');
    if (entry.waterIntakeMl != null)
      parts.add('Water: ${(entry.waterIntakeMl! / 1000).toStringAsFixed(1)}L');
    if (entry.workoutsCompleted != null)
      parts.add('Workouts: ${entry.workoutsCompleted}');

    final summary = parts.isNotEmpty ? parts.join(' · ') : 'Log entry';

    IconData icon;
    Color iconColor;
    if (entry.weight != null) {
      icon = CupertinoIcons.arrow_up_arrow_down;
      iconColor = AppColors.iosSystemTeal;
    } else if (entry.caloriesBurned != null) {
      icon = CupertinoIcons.flame_fill;
      iconColor = AppColors.iosSystemOrange;
    } else {
      icon = CupertinoIcons.chart_bar_fill;
      iconColor = AppColors.iosSystemGreen;
    }

    final now = DateTime.now();
    final diff = now.difference(entry.date);
    String dateStr;
    if (diff.inDays == 0) {
      dateStr = 'Today';
    } else if (diff.inDays == 1) {
      dateStr = 'Yesterday';
    } else if (diff.inDays < 7) {
      dateStr = '${diff.inDays}d ago';
    } else {
      dateStr = '${entry.date.day}/${entry.date.month}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            dateStr,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isDark
                  ? AppColors.iosLabelTertiaryDark
                  : AppColors.iosLabelTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Measurement chip widget ──────────────────────────────────────────────────

class _MeasurementChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MeasurementChip({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.iosFillTertiaryDark
            : AppColors.iosFillTertiary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          const SizedBox(height: 2),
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
      ),
    );
  }
}
