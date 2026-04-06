import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/core/widgets/ios_widgets.dart';

import 'package:fitpro/features/workout/widgets/exercise_tile.dart';

/// Detailed view of a single workout – iOS minimalist style.
class WorkoutDetailScreen extends ConsumerWidget {
  final String workoutId;

  const WorkoutDetailScreen({super.key, required this.workoutId});

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return AppColors.iosSystemGreen;
      case 'intermediate':
        return AppColors.iosSystemTeal;
      case 'advanced':
        return AppColors.iosSystemOrange;
      case 'expert':
        return AppColors.iosSystemRed;
      default:
        return AppColors.primary;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return CupertinoIcons.sportscourt_fill;
      case 'cardio':
        return CupertinoIcons.heart_circle_fill;
      case 'hiit':
        return CupertinoIcons.flame_fill;
      case 'yoga':
        return CupertinoIcons.tortoise_fill;
      case 'stretching':
        return CupertinoIcons.person_crop_circle;
      default:
        return CupertinoIcons.circle_grid_hex_fill;
    }
  }

  void _showActionSheet(BuildContext context, WidgetRef ref, WorkoutModel workout) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: Text(workout.name),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              context.pushNamed(RouteNames.workoutEditor, extra: workout);
            },
            child: const Text('Edit Workout'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _confirmDelete(context, ref, workout);
            },
            child: const Text('Delete Workout'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, WorkoutModel workout) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Delete Workout?'),
        content: Text('Are you sure you want to delete "${workout.name}"? This cannot be undone.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () async {
              Navigator.pop(context); // close dialog
              await ref.read(workoutListProvider.notifier).deleteWorkout(workout.id);
              if (context.mounted) context.pop(); // go back to list
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final listState = ref.watch(workoutListProvider);
    final favState = ref.watch(workoutFavoritesProvider);

    final workout = listState.workouts.cast<WorkoutModel?>().firstWhere(
          (w) => w!.id == workoutId,
          orElse: () => null,
        );

    if (workout == null) {
      return Scaffold(
        backgroundColor: isDark
            ? AppColors.iosGroupedBackgroundDark
            : AppColors.iosGroupedBackground,
        body: Center(
          child: CupertinoActivityIndicator(radius: 14),
        ),
      );
    }

    final isFav = favState.favoriteIds.contains(workout.id);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.iosGroupedBackgroundDark
          : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        slivers: [
          // Nav Bar
          CupertinoSliverNavigationBar(
            largeTitle: Text(workout.name),
            backgroundColor: isDark
                ? AppColors.iosGroupedBackgroundDark.withValues(alpha: 0.9)
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => ref
                      .read(workoutFavoritesProvider.notifier)
                      .toggleFavorite(workout.id),
                  child: Icon(
                    isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                    color: isFav ? AppColors.iosSystemRed : AppColors.primary,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _showActionSheet(context, ref, workout),
                  child: Icon(
                    CupertinoIcons.ellipsis_circle,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info block
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _categoryIcon(workout.category),
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workout.category.toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            if (workout.isPremium) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.iosSystemOrange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'PREMIUM',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _difficultyColor(workout.difficulty).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          workout.difficulty,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _difficultyColor(workout.difficulty),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                IOSSectionHeader('Overview', isDark: isDark),
                IOSGroupedCard(
                  isDark: isDark,
                  children: [
                    _StatsRow(workout: workout),
                  ],
                ),
                const SizedBox(height: 12),

                if (workout.description.isNotEmpty) ...[
                  IOSGroupedCard(
                    isDark: isDark,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          workout.description,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: isDark
                                ? AppColors.iosLabelPrimaryDark
                                : AppColors.iosLabelPrimary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                IOSSectionHeader('Exercises (${workout.exercises.length})', isDark: isDark),
                IOSGroupedCard(
                  isDark: isDark,
                  children: [
                    for (int i = 0; i < workout.exercises.length; i++) ...[
                      if (i > 0) IOSInsetDivider(isDark: isDark),
                      ExerciseTile(
                        exercise: workout.exercises[i],
                        index: i,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 32),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CupertinoButton(
                    onPressed: workout.isPremium
                        ? null
                        : () => context.pushNamed(
                              RouteNames.workoutSession,
                              pathParameters: {'workoutId': workout.id},
                            ),
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          workout.isPremium ? CupertinoIcons.lock_fill : CupertinoIcons.play_fill,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          workout.isPremium ? 'Unlock Premium' : 'Start Workout',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final WorkoutModel workout;

  const _StatsRow({required this.workout});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        _StatItem(
          icon: CupertinoIcons.timer,
          value: workout.durationMinutes.toTimeString,
          label: 'Duration',
          isDark: isDark,
        ),
        _divider(isDark),
        _StatItem(
          icon: CupertinoIcons.sportscourt_fill,
          value: '${workout.exercises.length}',
          label: 'Exercises',
          isDark: isDark,
        ),
        _divider(isDark),
        _StatItem(
          icon: CupertinoIcons.flame_fill,
          value: workout.estimatedCalories.toCalorieString,
          label: 'Calories',
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _divider(bool isDark) {
    return Container(
      height: 40,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: isDark ? AppColors.iosSeparatorDark : AppColors.iosSeparator,
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool isDark;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
            Text(
              label,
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
    );
  }
}
