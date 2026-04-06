import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/empty_state_widget.dart';
import 'package:fitpro/core/widgets/shimmer_loader.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/routing/route_names.dart';

import 'package:fitpro/repositories/workout_repository.dart';

import 'package:fitpro/features/workout/widgets/workout_card.dart';

/// Main workout list screen with iOS-style minimalist design.
class WorkoutListScreen extends ConsumerStatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  ConsumerState<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends ConsumerState<WorkoutListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workoutListProvider.notifier).loadWorkouts();
      ref.read(workoutFavoritesProvider.notifier).loadFavorites();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await ref.read(workoutListProvider.notifier).loadWorkouts();
    await ref.read(workoutFavoritesProvider.notifier).loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final state = ref.watch(workoutListProvider);
    final favState = ref.watch(workoutFavoritesProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ─── iOS Large Title Nav Bar ─────────────────────────
          CupertinoSliverNavigationBar(
            largeTitle: Text(
              'Workouts',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            backgroundColor: isDark 
                ? AppColors.backgroundDark.withValues(alpha: 0.9)
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => context.pushNamed(RouteNames.workoutHistory),
                  child: Icon(
                    CupertinoIcons.clock,
                    color: isDark ? AppColors.grey400 : AppColors.grey600,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => context.pushNamed(RouteNames.workoutFavorites),
                  child: Icon(
                    CupertinoIcons.heart_fill,
                    color: AppColors.iosSystemPink,
                  ),
                ),
              ],
            ),
          ),

          // ─── Pull to Refresh ─────────────────────────────────
          CupertinoSliverRefreshControl(
            onRefresh: _refresh,
          ),

          // ─── Search Bar ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: CupertinoSearchTextField(
                controller: _searchController,
                onChanged: (q) => ref.read(workoutListProvider.notifier).search(q),
                placeholder: 'Search workouts',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
                backgroundColor: isDark ? AppColors.surfaceDark : AppColors.white,
              ),
            ),
          ),

          // ─── Category Filter ─────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _IOSFilterChip(
                    label: 'All',
                    isSelected: state.categoryFilter == null,
                    onTap: () => ref.read(workoutListProvider.notifier).setCategoryFilter(null),
                    isDark: isDark,
                  ),
                  ...AppConstants.workoutCategories.map(
                    (cat) => _IOSFilterChip(
                      label: cat,
                      isSelected: state.categoryFilter == cat,
                      onTap: () => ref.read(workoutListProvider.notifier).setCategoryFilter(cat),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Difficulty Filter ───────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _IOSFilterChip(
                      label: 'Any Level',
                      isSelected: state.difficultyFilter == null,
                      onTap: () => ref.read(workoutListProvider.notifier).setDifficultyFilter(null),
                      isDark: isDark,
                      secondary: true,
                    ),
                    ...AppConstants.difficultyLevels.map(
                      (d) => _IOSFilterChip(
                        label: d,
                        isSelected: state.difficultyFilter == d,
                        onTap: () => ref.read(workoutListProvider.notifier).setDifficultyFilter(d),
                        isDark: isDark,
                        secondary: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // ─── Quick Generate Card ─────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _IOSGenerateWorkoutCard(isDark: isDark),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // ─── Section Header ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 8),
              child: Text(
                'ALL WORKOUTS',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.grey500 : AppColors.grey600,
                  letterSpacing: -0.08,
                ),
              ),
            ),
          ),

          // ─── Content ─────────────────────────────────────────
          if (state.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CupertinoActivityIndicator(),
              ),
            )
          else if (state.filtered.isEmpty)
            SliverToBoxAdapter(
              child: _EmptyWorkoutsState(
                hasFilters: state.searchQuery.isNotEmpty || state.categoryFilter != null,
                onClear: () {
                  _searchController.clear();
                  ref.read(workoutListProvider.notifier).clearFilters();
                },
                isDark: isDark,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final workout = state.filtered[index];
                    final isFav = favState.favoriteIds.contains(workout.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _IOSWorkoutRow(
                        workout: workout,
                        isFavorite: isFav,
                        onFavoriteToggle: () => ref
                            .read(workoutFavoritesProvider.notifier)
                            .toggleFavorite(workout.id),
                        onTap: () => context.pushNamed(
                          RouteNames.workoutDetail,
                          pathParameters: {'workoutId': workout.id},
                        ),
                        isDark: isDark,
                      ),
                    );
                  },
                  childCount: state.filtered.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => context.push('/workouts/custom'),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.iosSystemBlue,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.iosSystemBlue.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(CupertinoIcons.plus, color: AppColors.white, size: 28),
        ),
      ),
    );
  }
}

// ─── iOS Filter Chip ────────────────────────────────────────────────────────

class _IOSFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;
  final bool secondary;

  const _IOSFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minSize: 0,
        onPressed: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (secondary ? AppColors.iosSystemGreen : AppColors.iosSystemBlue)
                : (isDark ? AppColors.surfaceDark : AppColors.white),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? AppColors.white
                  : (isDark ? AppColors.grey400 : AppColors.grey600),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── iOS Generate Workout Card ──────────────────────────────────────────────

class _IOSGenerateWorkoutCard extends ConsumerWidget {
  final bool isDark;

  const _IOSGenerateWorkoutCard({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => _showGeneratorSheet(context, ref),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.iosSystemPurple.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                CupertinoIcons.sparkles,
                color: AppColors.iosSystemPurple,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Generate Workout',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    'AI-powered custom routine',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: isDark ? AppColors.grey500 : AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              color: isDark ? AppColors.grey600 : AppColors.grey400,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _showGeneratorSheet(BuildContext context, WidgetRef ref) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('Choose Focus Area', style: GoogleFonts.poppins(fontSize: 14)),
        message: Text('Generate a personalized workout', style: GoogleFonts.poppins(fontSize: 12)),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _generateWorkout(context, ref, 'Full Body');
            },
            child: Text('Full Body', style: GoogleFonts.poppins()),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _generateWorkout(context, ref, 'Upper Body');
            },
            child: Text('Upper Body', style: GoogleFonts.poppins()),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _generateWorkout(context, ref, 'Lower Body');
            },
            child: Text('Lower Body', style: GoogleFonts.poppins()),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: GoogleFonts.poppins()),
        ),
      ),
    );
  }

  Future<void> _generateWorkout(BuildContext context, WidgetRef ref, String focus) async {
    try {
      showCupertinoDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CupertinoActivityIndicator(radius: 16)),
      );

      final repo = ref.read(workoutRepositoryProvider);
      final allExercises = await repo.getAllExercises();
      
      final math.Random random = math.Random();
      final List<ExerciseModel> selected = [];
      
      if (focus == 'Full Body') {
        allExercises.shuffle(random);
        selected.addAll(allExercises.take(5));
      } else if (focus == 'Upper Body') {
        final upper = allExercises.where((e) => ['Chest', 'Back', 'Arms', 'Shoulders'].contains(e.muscleGroup)).toList();
        upper.shuffle(random);
        selected.addAll(upper.take(5));
      } else if (focus == 'Lower Body') {
        final lower = allExercises.where((e) => e.muscleGroup == 'Legs').toList();
        lower.shuffle(random);
        selected.addAll(lower.take(5));
      }

      int duration = selected.fold(0, (s, e) => s + e.duration);
      double cals = selected.fold(0.0, (s, e) => s + e.calories);

      final workout = WorkoutModel(
        id: 'wod_${DateTime.now().millisecondsSinceEpoch}',
        name: 'WOD: $focus',
        description: 'Auto-generated $focus workout.',
        category: 'Strength',
        difficulty: 'Intermediate',
        durationMinutes: (duration / 60).ceil(),
        estimatedCalories: cals,
        exercises: selected,
        createdBy: 'system',
        createdAt: DateTime.now(),
      );

      if (!context.mounted) return;
      Navigator.pop(context);

      await ref.read(workoutListProvider.notifier).createWorkout(workout);
      
      if (!context.mounted) return;
      context.pushNamed(RouteNames.workoutDetail, pathParameters: {'workoutId': workout.id});
    } catch (e) {
      if (!context.mounted) return;
      if (Navigator.canPop(context)) Navigator.pop(context);
    }
  }
}

// ─── iOS Workout Row ────────────────────────────────────────────────────────

class _IOSWorkoutRow extends StatelessWidget {
  final WorkoutModel workout;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;
  final bool isDark;

  const _IOSWorkoutRow({
    required this.workout,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onTap,
    required this.isDark,
  });

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return AppColors.iosSystemGreen;
      case 'intermediate':
        return AppColors.iosSystemOrange;
      case 'advanced':
        return AppColors.iosSystemRed;
      default:
        return AppColors.iosSystemBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _difficultyColor(workout.difficulty).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                CupertinoIcons.flame_fill,
                color: _difficultyColor(workout.difficulty),
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.clock,
                        size: 14,
                        color: isDark ? AppColors.grey500 : AppColors.grey500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${workout.durationMinutes} min',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: isDark ? AppColors.grey500 : AppColors.grey500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _difficultyColor(workout.difficulty).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          workout.difficulty,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _difficultyColor(workout.difficulty),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Favorite
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 0,
              onPressed: onFavoriteToggle,
              child: Icon(
                isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                color: isFavorite ? AppColors.iosSystemPink : (isDark ? AppColors.grey600 : AppColors.grey400),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ────────────────────────────────────────────────────────────

class _EmptyWorkoutsState extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onClear;
  final bool isDark;

  const _EmptyWorkoutsState({
    required this.hasFilters,
    required this.onClear,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            CupertinoIcons.search,
            size: 48,
            color: isDark ? AppColors.grey600 : AppColors.grey400,
          ),
          const SizedBox(height: 16),
          Text(
            'No workouts found',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your filters'
                : 'Create your first workout to get started',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark ? AppColors.grey500 : AppColors.grey500,
            ),
            textAlign: TextAlign.center,
          ),
          if (hasFilters) ...[
            const SizedBox(height: 20),
            CupertinoButton(
              color: AppColors.iosSystemBlue,
              borderRadius: BorderRadius.circular(8),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              onPressed: onClear,
              child: Text(
                'Clear Filters',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
