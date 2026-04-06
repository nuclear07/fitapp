import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/providers/workout_provider.dart';

/// Screen for creating or editing a custom workout.
///
/// Contains a form with workout name, category, difficulty, description,
/// a searchable exercise selector, reorderable exercise list, and save action.
class CustomWorkoutScreen extends ConsumerStatefulWidget {
  final WorkoutModel? workoutToEdit;
  
  const CustomWorkoutScreen({super.key, this.workoutToEdit});

  @override
  ConsumerState<CustomWorkoutScreen> createState() =>
      _CustomWorkoutScreenState();
}

class _CustomWorkoutScreenState extends ConsumerState<CustomWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _exerciseSearchController = TextEditingController();

  String _selectedCategory = AppConstants.workoutCategories.first;
  String _selectedDifficulty = AppConstants.difficultyLevels.first;
  final List<ExerciseModel> _selectedExercises = [];
  bool _isSaving = false;
  
  bool get _isEditMode => widget.workoutToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final w = widget.workoutToEdit!;
      _nameController.text = w.name;
      _descriptionController.text = w.description;
      _selectedCategory = w.category;
      _selectedDifficulty = w.difficulty;
      _selectedExercises.addAll(w.exercises);
    }
  }

  // Available exercises pulled from existing workouts.
  List<ExerciseModel> get _availableExercises {
    final workouts = ref.read(workoutListProvider).workouts;
    final all = <String, ExerciseModel>{};
    for (final w in workouts) {
      for (final e in w.exercises) {
        all.putIfAbsent(e.id, () => e);
      }
    }
    return all.values.toList();
  }

  List<ExerciseModel> get _filteredAvailable {
    final query = _exerciseSearchController.text.toLowerCase();
    if (query.isEmpty) return _availableExercises;
    return _availableExercises
        .where((e) =>
            e.name.toLowerCase().contains(query) ||
            e.muscleGroup.toLowerCase().contains(query))
        .toList();
  }

  int get _totalDurationMinutes =>
      (_selectedExercises.fold<int>(0, (s, e) => s + e.duration) / 60).ceil();

  double get _totalCalories =>
      _selectedExercises.fold<double>(0, (s, e) => s + e.calories);

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _exerciseSearchController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one exercise.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final workout = WorkoutModel(
      id: _isEditMode ? widget.workoutToEdit!.id : 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      durationMinutes: _totalDurationMinutes,
      estimatedCalories: _totalCalories,
      exercises: List.from(_selectedExercises),
      createdBy: _isEditMode ? widget.workoutToEdit!.createdBy : 'user',
      createdAt: _isEditMode ? widget.workoutToEdit!.createdAt : DateTime.now(),
    );

    try {
      if (_isEditMode) {
        await ref.read(workoutListProvider.notifier).updateWorkout(workout);
      } else {
        await ref.read(workoutListProvider.notifier).createWorkout(workout);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save workout: $e')),
        );
      }
      return;
    }

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditMode ? '${workout.name} updated!' : '${workout.name} created!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color:
                  isDark ? AppColors.iosLabelPrimaryDark : AppColors.grey700),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEditMode ? 'Edit Workout' : 'Create Workout',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          physics: const BouncingScrollPhysics(),
          children: [
            // ── Workout Name ────────────────────────────────────
            _SectionTitle(label: 'Workout Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
              decoration: _inputDecoration(context, 'e.g. Upper Body Blaster'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),

            // ── Category ────────────────────────────────────────
            _SectionTitle(label: 'Category'),
            const SizedBox(height: 8),
            _DropdownField<String>(
              value: _selectedCategory,
              items: AppConstants.workoutCategories,
              isDark: isDark,
              onChanged: (v) => setState(() => _selectedCategory = v!),
            ),
            const SizedBox(height: 20),

            // ── Difficulty ──────────────────────────────────────
            _SectionTitle(label: 'Difficulty'),
            const SizedBox(height: 8),
            _DropdownField<String>(
              value: _selectedDifficulty,
              items: AppConstants.difficultyLevels,
              isDark: isDark,
              onChanged: (v) => setState(() => _selectedDifficulty = v!),
            ),
            const SizedBox(height: 20),

            // ── Description ─────────────────────────────────────
            _SectionTitle(label: 'Description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
              decoration: _inputDecoration(context, 'Describe your workout…'),
            ),
            const SizedBox(height: 28),

            // ── Selected Exercises ──────────────────────────────
            Row(
              children: [
                _SectionTitle(label: 'Exercises'),
                const Spacer(),
                if (_selectedExercises.isNotEmpty)
                  Text(
                    '${_selectedExercises.length} selected',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            if (_selectedExercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.grey100,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.grey800 : AppColors.grey300,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Center(
                  child: Text(
                    'No exercises added yet.\nTap the button below to add.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _selectedExercises.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex--;
                    final item = _selectedExercises.removeAt(oldIndex);
                    _selectedExercises.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final ex = _selectedExercises[index];
                  return _ReorderableExerciseItem(
                    key: ValueKey(ex.id + index.toString()),
                    exercise: ex,
                    index: index,
                    isDark: isDark,
                    onRemove: () =>
                        setState(() => _selectedExercises.removeAt(index)),
                  );
                },
              ),

            const SizedBox(height: 12),
            FitProButton.outlined(
              label: 'Add Exercise',
              icon: Icons.add_rounded,
              onPressed: () => _showExercisePicker(context),
            ),
            const SizedBox(height: 28),

            // ── Summary ─────────────────────────────────────────
            if (_selectedExercises.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryItem(
                        label: 'Duration',
                        value: _totalDurationMinutes.toTimeString),
                    _SummaryItem(
                        label: 'Calories',
                        value: _totalCalories.toCalorieString),
                    _SummaryItem(
                        label: 'Exercises',
                        value: '${_selectedExercises.length}'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ── Save Button ─────────────────────────────────────
            FitProButton.primary(
              label: 'Save Workout',
              icon: Icons.save_rounded,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  // ── Exercise picker bottom-sheet ─────────────────────────────────────

  void _showExercisePicker(BuildContext context) {
    final isDark = context.isDarkMode;
    _exerciseSearchController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = _filteredAvailable;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              maxChildSize: 0.9,
              builder: (_, controller) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    children: [
                      // Handle
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.grey400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Select Exercise',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search
                      TextField(
                        controller: _exerciseSearchController,
                        onChanged: (_) => setSheetState(() {}),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                        decoration: _inputDecoration(
                            context, 'Search exercises…',
                            prefixIcon: Icons.search_rounded),
                      ),
                      const SizedBox(height: 12),

                      // List
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'No exercises found.',
                                  style: GoogleFonts.poppins(
                                    color: isDark
                                        ? AppColors.iosLabelSecondaryDark
                                        : AppColors.iosLabelSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: controller,
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 6),
                                itemBuilder: (_, index) {
                                  final ex = filtered[index];
                                  final alreadyAdded = _selectedExercises
                                      .any((s) => s.id == ex.id);
                                  return ListTile(
                                    dense: true,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    tileColor: alreadyAdded
                                        ? AppColors.primary
                                            .withValues(alpha: 0.08)
                                        : null,
                                    leading: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: AppColors.primary
                                          .withValues(alpha: 0.12),
                                      child: Icon(
                                        Icons.fitness_center_rounded,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    title: Text(
                                      ex.name,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.iosLabelPrimaryDark
                                            : AppColors.iosLabelPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${ex.muscleGroup}  •  ${ex.duration}s',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppColors.iosLabelSecondaryDark
                                            : AppColors.iosLabelSecondary,
                                      ),
                                    ),
                                    trailing: Icon(
                                      alreadyAdded
                                          ? Icons.check_circle_rounded
                                          : Icons.add_circle_outline_rounded,
                                      color: alreadyAdded
                                          ? AppColors.success
                                          : AppColors.primary,
                                    ),
                                    onTap: () {
                                      setState(() {
                                        if (alreadyAdded) {
                                          _selectedExercises.removeWhere(
                                              (e) => e.id == ex.id);
                                        } else {
                                          _selectedExercises.add(ex);
                                        }
                                      });
                                      setSheetState(() {});
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ── Input decoration helper ──────────────────────────────────────────

  InputDecoration _inputDecoration(BuildContext context, String hint,
      {IconData? prefixIcon}) {
    final isDark = context.isDarkMode;
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 14,
        color:
            isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
      ),
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
      filled: true,
      fillColor: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.grey100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? AppColors.grey800 : AppColors.grey300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String label;

  const _SectionTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: isDark
            ? AppColors.iosLabelPrimaryDark
            : AppColors.iosLabelPrimary,
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final bool isDark;
  final ValueChanged<T?> onChanged;

  const _DropdownField({
    required this.value,
    required this.items,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.grey100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.grey800 : AppColors.grey300,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor:
              isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
          items: items
              .map((i) => DropdownMenuItem(
                    value: i,
                    child: Text(i.toString()),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ReorderableExerciseItem extends StatelessWidget {
  final ExerciseModel exercise;
  final int index;
  final bool isDark;
  final VoidCallback onRemove;

  const _ReorderableExerciseItem({
    super.key,
    required this.exercise,
    required this.index,
    required this.isDark,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.grey800 : AppColors.grey200,
        ),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: ReorderableDragStartListener(
          index: index,
          child: Icon(Icons.drag_handle_rounded,
              color: isDark ? AppColors.grey500 : AppColors.grey400),
        ),
        title: Text(
          exercise.name,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
        ),
        subtitle: Text(
          '${exercise.muscleGroup}  •  ${exercise.duration}s',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.remove_circle_outline_rounded,
              color: AppColors.error, size: 22),
          onPressed: onRemove,
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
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
      ],
    );
  }
}
