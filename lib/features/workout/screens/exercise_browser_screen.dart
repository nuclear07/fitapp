import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/providers/api_exercises_provider.dart';
import 'package:fitpro/services/api/wger_api_service.dart';
import 'package:fitpro/features/workout/screens/exercise_editor_screen.dart';

/// Full-screen exercise browser that fetches from the wger API.
///
/// When [selectionMode] is true, tapping an exercise returns it via
/// `Navigator.pop(context, exercise)` for use in workout builders.
class ExerciseBrowserScreen extends ConsumerStatefulWidget {
  final bool selectionMode;

  const ExerciseBrowserScreen({super.key, this.selectionMode = false});

  @override
  ConsumerState<ExerciseBrowserScreen> createState() =>
      _ExerciseBrowserScreenState();
}

class _ExerciseBrowserScreenState extends ConsumerState<ExerciseBrowserScreen> {
  String _selectedGroup = 'All';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    // Watch exercises for the selected muscle group
    final exercisesAsync = _selectedGroup == 'All'
        ? ref.watch(apiExercisesProvider)
        : ref.watch(apiExercisesByGroupProvider(_selectedGroup));

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.iosGroupedBackgroundDark
          : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ─── Nav Bar ──────────────────────────────────────
          CupertinoSliverNavigationBar(
            largeTitle: Text(
              widget.selectionMode ? 'Add Exercise' : 'Exercise Library',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            backgroundColor: isDark
                ? AppColors.iosGroupedBackgroundDark.withValues(alpha: 0.9)
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              child: const Icon(CupertinoIcons.back),
            ),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _createCustomExercise,
              child: const Icon(CupertinoIcons.add),
            ),
          ),

          // ─── Search Bar ───────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: CupertinoSearchTextField(
                controller: _searchController,
                onChanged: (q) => setState(() => _searchQuery = q),
                placeholder: 'Search exercises',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
                backgroundColor: isDark
                    ? AppColors.iosGroupedBackgroundSecondaryDark
                    : Colors.white,
              ),
            ),
          ),

          // ─── Category Filter Chips ────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: WgerApiService.muscleGroups.map((group) {
                  final isSelected = _selectedGroup == group;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      minSize: 0,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.iosGroupedBackgroundSecondaryDark
                              : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                      onPressed: () =>
                          setState(() => _selectedGroup = group),
                      child: Text(
                        group,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.iosLabelPrimaryDark
                                  : AppColors.iosLabelPrimary),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ─── Exercise List ────────────────────────────────
          exercisesAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 64),
                child: Center(child: CupertinoActivityIndicator(radius: 14)),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: _errorState(e.toString(), isDark),
            ),
            data: (exercises) {
              // Client-side search filter
              var filtered = exercises;
              if (_searchQuery.isNotEmpty) {
                final q = _searchQuery.toLowerCase();
                filtered = exercises
                    .where((e) =>
                        e.name.toLowerCase().contains(q) ||
                        e.muscleGroup.toLowerCase().contains(q))
                    .toList();
              }

              if (filtered.isEmpty) {
                return SliverToBoxAdapter(
                  child: _emptyState(isDark),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final exercise = filtered[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 3),
                      child: _ExerciseRow(
                        exercise: exercise,
                        isDark: isDark,
                        onTap: () => _onExerciseTap(exercise),
                      ),
                    );
                  },
                  childCount: filtered.length,
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _onExerciseTap(ExerciseModel exercise) {
    if (widget.selectionMode) {
      Navigator.pop(context, exercise);
    } else {
      _showExerciseDetail(exercise);
    }
  }

  void _showExerciseDetail(ExerciseModel exercise) {
    final isDark = context.isDarkMode;
    showCupertinoModalPopup(
      context: context,
      builder: (_) => _ExerciseDetailSheet(exercise: exercise, isDark: isDark),
    );
  }

  Future<void> _createCustomExercise() async {
    final result = await Navigator.push<ExerciseModel>(
      context,
      CupertinoPageRoute(
        builder: (_) => const ExerciseEditorScreen(),
      ),
    );
    if (result != null && mounted) {
      if (widget.selectionMode) {
        Navigator.pop(context, result);
      }
    }
  }

  Widget _emptyState(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Center(
        child: Column(
          children: [
            Icon(
              CupertinoIcons.search,
              size: 48,
              color: isDark ? AppColors.grey600 : AppColors.grey400,
            ),
            const SizedBox(height: 12),
            Text(
              'No exercises found',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Try a different search or category',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark ? AppColors.grey500 : AppColors.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState(String error, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            const Icon(CupertinoIcons.wifi_slash, size: 48, color: AppColors.grey500),
            const SizedBox(height: 12),
            Text(
              'Failed to load exercises',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Check your internet connection',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey500),
            ),
            const SizedBox(height: 16),
            CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              onPressed: () {
                ref.invalidate(apiExercisesProvider);
              },
              child: Text('Retry', style: GoogleFonts.poppins(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Exercise Row ───────────────────────────────────────────────────────────

class _ExerciseRow extends StatelessWidget {
  final ExerciseModel exercise;
  final bool isDark;
  final VoidCallback onTap;

  const _ExerciseRow({
    required this.exercise,
    required this.isDark,
    required this.onTap,
  });

  Color _groupColor(String group) {
    switch (group.toLowerCase()) {
      case 'chest':
        return AppColors.iosSystemBlue;
      case 'back':
        return AppColors.iosSystemPurple;
      case 'legs':
      case 'calves':
        return AppColors.iosSystemOrange;
      case 'arms':
        return AppColors.iosSystemPink;
      case 'shoulders':
        return AppColors.iosSystemTeal;
      case 'abs':
        return AppColors.iosSystemRed;
      default:
        return AppColors.iosSystemGreen;
    }
  }

  IconData _groupIcon(String group) {
    switch (group.toLowerCase()) {
      case 'chest':
        return CupertinoIcons.bolt_fill;
      case 'back':
        return CupertinoIcons.arrow_up_circle_fill;
      case 'legs':
      case 'calves':
        return CupertinoIcons.arrow_down_circle_fill;
      case 'arms':
        return CupertinoIcons.hand_raised_fill;
      case 'shoulders':
        return CupertinoIcons.arrow_up_left_circle_fill;
      case 'abs':
        return CupertinoIcons.flame_fill;
      default:
        return CupertinoIcons.sportscourt_fill;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _groupColor(exercise.muscleGroup);

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.iosGroupedBackgroundSecondaryDark
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _groupIcon(exercise.muscleGroup),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          exercise.muscleGroup,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${exercise.sets ?? 3}×${exercise.reps ?? 12}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? AppColors.grey500 : AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: isDark ? AppColors.grey600 : AppColors.grey400,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Exercise Detail Bottom Sheet ───────────────────────────────────────────

class _ExerciseDetailSheet extends StatelessWidget {
  final ExerciseModel exercise;
  final bool isDark;

  const _ExerciseDetailSheet({
    required this.exercise,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.iosGroupedBackgroundDark
            : AppColors.iosGroupedBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.grey600 : AppColors.grey300,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              exercise.name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              exercise.muscleGroup,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              exercise.description,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('Sets', '${exercise.sets ?? 3}', isDark),
                _statItem('Reps', '${exercise.reps ?? 12}', isDark),
                _statItem('Duration', '${exercise.duration}s', isDark),
                _statItem('Cal/set', '${exercise.calories.toStringAsFixed(0)}', isDark),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Done',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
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
    );
  }
}
