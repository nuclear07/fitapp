import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/utils/helpers.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/core/widgets/stat_card.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/providers/workout_provider.dart';

import 'package:fitpro/features/workout/widgets/workout_timer.dart';

/// Active workout session screen.
///
/// Displays the current exercise, a countdown/elapsed timer, progress
/// indicator, pause/resume, skip, automatic 30-second rest between exercises,
/// and a celebration summary when completed.
class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final String workoutId;

  const WorkoutSessionScreen({super.key, required this.workoutId});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  static const int _restDuration = 30; // seconds

  bool _isResting = false;
  int _restSecondsLeft = _restDuration;
  Timer? _restTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startSession());
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

  void _startSession() {
    final listState = ref.read(workoutListProvider);
    final workout = listState.workouts.cast<WorkoutModel?>().firstWhere(
          (w) => w!.id == widget.workoutId,
          orElse: () => null,
        );
    if (workout != null) {
      ref.read(workoutSessionProvider.notifier).startWorkout(workout);
    }
  }

  void _togglePause() {
    final session = ref.read(workoutSessionProvider);
    if (session.isPaused) {
      ref.read(workoutSessionProvider.notifier).resume();
    } else {
      ref.read(workoutSessionProvider.notifier).pause();
    }
  }

  void _skipExercise() {
    if (_isResting) {
      _cancelRest();
      return;
    }
    _startRestPhase();
  }

  void _nextExercise() {
    _startRestPhase();
  }

  void _startRestPhase() {
    final session = ref.read(workoutSessionProvider);
    final workout = session.workout;
    if (workout == null) return;

    // If it was the last exercise, complete directly.
    if (session.currentExerciseIndex >= workout.exercises.length - 1) {
      ref.read(workoutSessionProvider.notifier).nextExercise();
      _onCompleted();
      return;
    }

    ref.read(workoutSessionProvider.notifier).pause();
    setState(() {
      _isResting = true;
      _restSecondsLeft = _restDuration;
    });

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_restSecondsLeft <= 1) {
        _cancelRest();
        ref.read(workoutSessionProvider.notifier).nextExercise();
        ref.read(workoutSessionProvider.notifier).resume();
      } else {
        setState(() => _restSecondsLeft--);
      }
    });
  }

  void _cancelRest() {
    _restTimer?.cancel();
    setState(() => _isResting = false);
    final session = ref.read(workoutSessionProvider);
    if (!session.isCompleted) {
      ref.read(workoutSessionProvider.notifier).nextExercise();
      ref.read(workoutSessionProvider.notifier).resume();
    }
  }

  void _onCompleted() {
    // Celebration triggered by completed state.
  }

  void _finishAndExit() {
    ref.read(workoutSessionProvider.notifier).cancelWorkout();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final session = ref.watch(workoutSessionProvider);
    final workout = session.workout;

    if (workout == null) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Completed view
    if (session.isCompleted) {
      return _CompletedView(
        workout: workout,
        session: session,
        onDone: _finishAndExit,
        isDark: isDark,
      );
    }

    final currentExercise = workout.exercises[session.currentExerciseIndex];
    final progress =
        (session.currentExerciseIndex + 1) / workout.exercises.length;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded,
              color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.grey700),
          onPressed: () => _showExitDialog(context),
        ),
        title: Text(
          workout.name,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Progress Bar ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Exercise ${session.currentExerciseIndex + 1} of ${workout.exercises.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Timer ─────────────────────────────────────────────
            WorkoutTimer(
              elapsedSeconds:
                  _isResting ? _restSecondsLeft : session.elapsedSeconds,
              totalSeconds:
                  _isResting ? _restDuration : currentExercise.duration,
              isRestPhase: _isResting,
              isRunning: session.isRunning && !_isResting,
              onToggle: _isResting ? null : _togglePause,
            ),
            const SizedBox(height: 28),

            // ── Exercise Info ─────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    if (_isResting) ...[
                      Text(
                        'Rest',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gradientGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Next: ${workout.exercises.length > session.currentExerciseIndex + 1 ? workout.exercises[session.currentExerciseIndex + 1].name : "Finish"}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.iosLabelSecondaryDark
                              : AppColors.iosLabelSecondary,
                        ),
                      ),
                    ] else ...[
                      Text(
                        currentExercise.name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentExercise.muscleGroup,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (currentExercise.description.isNotEmpty)
                        Flexible(
                          child: SingleChildScrollView(
                            child: Text(
                              currentExercise.description,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.6,
                                color: isDark
                                    ? AppColors.iosLabelSecondaryDark
                                    : AppColors.iosLabelSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),

            // ── Action Buttons ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  // Skip / End rest
                  Expanded(
                    child: FitProButton.outlined(
                      label: _isResting ? 'Skip Rest' : 'Skip',
                      icon: Icons.skip_next_rounded,
                      onPressed: _skipExercise,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Next / Pause
                  Expanded(
                    child: FitProButton.primary(
                      label: _isResting
                          ? 'Skip Rest'
                          : (session.isPaused ? 'Resume' : 'Next'),
                      icon: _isResting
                          ? Icons.fast_forward_rounded
                          : (session.isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.navigate_next_rounded),
                      onPressed:
                          _isResting ? _cancelRest : _nextExercise,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showExitDialog(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'End Workout?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Your progress will be lost. Are you sure?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'End',
              style:
                  GoogleFonts.poppins(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (shouldExit == true && context.mounted) {
      ref.read(workoutSessionProvider.notifier).cancelWorkout();
      context.pop();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Completed celebration view
// ─────────────────────────────────────────────────────────────────────────────

class _CompletedView extends StatelessWidget {
  final WorkoutModel workout;
  final WorkoutSessionState session;
  final VoidCallback onDone;
  final bool isDark;

  const _CompletedView({
    required this.workout,
    required this.session,
    required this.onDone,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Trophy icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      size: 52,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Workout Complete!',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    workout.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Summary stats
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Time',
                          value: Helpers.formatTimer(session.elapsedSeconds),
                          icon: Icons.timer_outlined,
                          isCompact: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Calories',
                          value: session.caloriesBurned.toCalorieString,
                          icon: Icons.local_fire_department_outlined,
                          isCompact: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Exercises',
                          value: '${session.completedExerciseIds.length}',
                          icon: Icons.fitness_center_rounded,
                          isCompact: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  FitProButton.primary(
                    label: 'Done',
                    icon: Icons.check_rounded,
                    onPressed: onDone,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
