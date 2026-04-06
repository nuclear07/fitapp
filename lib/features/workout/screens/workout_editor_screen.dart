import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/features/workout/screens/exercise_browser_screen.dart';
import 'package:fitpro/features/workout/screens/exercise_editor_screen.dart';

/// Unified screen for creating or editing a workout.
///
/// When [workout] is provided, the screen pre-fills for editing.
/// Otherwise, it starts fresh for creating a new workout.
class WorkoutEditorScreen extends ConsumerStatefulWidget {
  final WorkoutModel? workout;

  const WorkoutEditorScreen({super.key, this.workout});

  @override
  ConsumerState<WorkoutEditorScreen> createState() =>
      _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late String _selectedCategory;
  late String _selectedDifficulty;
  late List<ExerciseModel> _selectedExercises;
  bool _isSaving = false;

  bool get _isEditing => widget.workout != null;

  int get _totalDurationMinutes =>
      (_selectedExercises.fold<int>(0, (s, e) => s + e.duration * (e.sets ?? 3)) / 60)
          .ceil();

  double get _totalCalories =>
      _selectedExercises.fold<double>(0, (s, e) => s + e.calories * (e.sets ?? 3));

  @override
  void initState() {
    super.initState();
    final w = widget.workout;
    _nameController = TextEditingController(text: w?.name ?? '');
    _descriptionController = TextEditingController(text: w?.description ?? '');
    _selectedCategory = w?.category ?? AppConstants.workoutCategories.first;
    _selectedDifficulty = w?.difficulty ?? AppConstants.difficultyLevels.first;
    _selectedExercises = List.from(w?.exercises ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedExercises.isEmpty) {
      _showError('Add at least one exercise.');
      return;
    }

    setState(() => _isSaving = true);

    final workout = WorkoutModel(
      id: widget.workout?.id ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      durationMinutes: _totalDurationMinutes > 0 ? _totalDurationMinutes : 15,
      estimatedCalories: _totalCalories > 0 ? _totalCalories : 100,
      exercises: List.from(_selectedExercises),
      createdBy: 'user',
      createdAt: widget.workout?.createdAt ?? DateTime.now(),
    );

    try {
      await ref.read(workoutListProvider.notifier).createWorkout(workout);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showError('Failed to save workout.');
      }
    }
  }

  void _showError(String msg) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(msg),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Future<void> _addFromBrowser() async {
    final exercise = await Navigator.push<ExerciseModel>(
      context,
      CupertinoPageRoute(
        builder: (_) => const ExerciseBrowserScreen(selectionMode: true),
      ),
    );
    if (exercise != null && mounted) {
      setState(() => _selectedExercises.add(exercise));
    }
  }

  Future<void> _addCustomExercise() async {
    final exercise = await Navigator.push<ExerciseModel>(
      context,
      CupertinoPageRoute(
        builder: (_) => const ExerciseEditorScreen(),
      ),
    );
    if (exercise != null && mounted) {
      setState(() => _selectedExercises.add(exercise));
    }
  }

  Future<void> _editExercise(int index) async {
    final exercise = await Navigator.push<ExerciseModel>(
      context,
      CupertinoPageRoute(
        builder: (_) => ExerciseEditorScreen(exercise: _selectedExercises[index]),
      ),
    );
    if (exercise != null && mounted) {
      setState(() => _selectedExercises[index] = exercise);
    }
  }

  void _removeExercise(int index) {
    setState(() => _selectedExercises.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.iosGroupedBackgroundDark
          : AppColors.iosGroupedBackground,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.iosGroupedBackgroundDark
            : AppColors.iosGroupedBackground,
        elevation: 0,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Workout' : 'New Workout',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
          ),
        ),
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.only(right: 16),
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const CupertinoActivityIndicator()
                : Text(
                    'Save',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // ─── Name ──────────────────────────────────────
            _sectionHeader('WORKOUT NAME', isDark),
            const SizedBox(height: 6),
            _iosTextField(
              controller: _nameController,
              placeholder: 'e.g. Morning Push Day',
              isDark: isDark,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),

            const SizedBox(height: 24),

            // ─── Description ───────────────────────────────
            _sectionHeader('DESCRIPTION', isDark),
            const SizedBox(height: 6),
            _iosTextField(
              controller: _descriptionController,
              placeholder: 'Optional description...',
              isDark: isDark,
              maxLines: 3,
            ),

            const SizedBox(height: 24),

            // ─── Category & Difficulty ─────────────────────
            _sectionHeader('CATEGORY & DIFFICULTY', isDark),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.iosGroupedBackgroundSecondaryDark
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _pickerRow('Category', _selectedCategory, AppConstants.workoutCategories, isDark,
                      (v) => setState(() => _selectedCategory = v)),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: isDark ? AppColors.iosSeparatorDark : AppColors.iosSeparator,
                    ),
                  ),
                  _pickerRow('Difficulty', _selectedDifficulty, AppConstants.difficultyLevels, isDark,
                      (v) => setState(() => _selectedDifficulty = v)),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── Stats Summary ─────────────────────────────
            if (_selectedExercises.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statBadge('Exercises', '${_selectedExercises.length}'),
                    _statBadge('Duration', '~$_totalDurationMinutes min'),
                    _statBadge('Calories', '~${_totalCalories.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ─── Exercises Section ─────────────────────────
            _sectionHeader(
              'EXERCISES (${_selectedExercises.length})',
              isDark,
            ),
            const SizedBox(height: 6),

            // Exercise list
            if (_selectedExercises.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.iosGroupedBackgroundSecondaryDark
                      : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _selectedExercises.length,
                  onReorder: (old, newIdx) {
                    setState(() {
                      if (newIdx > old) newIdx--;
                      final item = _selectedExercises.removeAt(old);
                      _selectedExercises.insert(newIdx, item);
                    });
                  },
                  itemBuilder: (ctx, i) {
                    final ex = _selectedExercises[i];
                    return _exerciseTile(ex, i, isDark);
                  },
                ),
              ),

            const SizedBox(height: 12),

            // Add exercise buttons
            Row(
              children: [
                Expanded(
                  child: CupertinoButton(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onPressed: _addFromBrowser,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(CupertinoIcons.search, size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          'Browse Library',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CupertinoButton(
                    color: isDark
                        ? AppColors.iosGroupedBackgroundSecondaryDark
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onPressed: _addCustomExercise,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(CupertinoIcons.add, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Custom',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _exerciseTile(ExerciseModel ex, int index, bool isDark) {
    return Dismissible(
      key: ValueKey('${ex.id}_$index'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeExercise(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.iosSystemRed,
        child: const Icon(CupertinoIcons.delete, color: Colors.white),
      ),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _editExercise(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: index < _selectedExercises.length - 1
                ? Border(
                    bottom: BorderSide(
                      color: isDark ? AppColors.iosSeparatorDark : AppColors.iosSeparator,
                      width: 0.5,
                    ),
                  )
                : null,
          ),
          child: Row(
            children: [
              // Drag handle
              Icon(
                CupertinoIcons.line_horizontal_3,
                size: 18,
                color: isDark ? AppColors.grey600 : AppColors.grey400,
              ),
              const SizedBox(width: 12),
              // Exercise info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.name,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.iosLabelPrimaryDark
                            : AppColors.iosLabelPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${ex.muscleGroup} • ${ex.sets ?? 3}×${ex.reps ?? 12}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? AppColors.grey500 : AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
              // Edit chevron
              Icon(
                CupertinoIcons.pencil,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
          letterSpacing: -0.08,
        ),
      ),
    );
  }

  Widget _iosTextField({
    required TextEditingController controller,
    required String placeholder,
    required bool isDark,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: placeholder,
          hintStyle: GoogleFonts.poppins(
            fontSize: 16,
            color: isDark ? AppColors.grey600 : AppColors.grey400,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _pickerRow(
    String label,
    String value,
    List<String> options,
    bool isDark,
    ValueChanged<String> onChanged,
  ) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onPressed: () {
        showCupertinoModalPopup(
          context: context,
          builder: (_) => _QuickPicker(
            options: options,
            selected: value,
            onSelected: onChanged,
          ),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: isDark ? AppColors.grey500 : AppColors.grey500,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: isDark ? AppColors.grey600 : AppColors.grey400,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBadge(String label, String value) {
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
            fontSize: 12,
            color: AppColors.primary.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

// ─── Quick Picker ───────────────────────────────────────────────────────────

class _QuickPicker extends StatefulWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _QuickPicker({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_QuickPicker> createState() => _QuickPickerState();
}

class _QuickPickerState extends State<_QuickPicker> {
  late int _idx;

  @override
  void initState() {
    super.initState();
    _idx = widget.options.indexOf(widget.selected);
    if (_idx < 0) _idx = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CupertinoButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
              CupertinoButton(
                child: const Text('Done'),
                onPressed: () {
                  widget.onSelected(widget.options[_idx]);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: FixedExtentScrollController(initialItem: _idx),
              magnification: 1.2,
              squeeze: 1.2,
              useMagnifier: true,
              itemExtent: 36,
              onSelectedItemChanged: (i) => _idx = i,
              children: widget.options.map((o) {
                return Center(child: Text(o, style: GoogleFonts.poppins(fontSize: 18)));
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
