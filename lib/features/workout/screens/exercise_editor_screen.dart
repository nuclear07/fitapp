import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/services/api/wger_api_service.dart';

/// Screen to create or edit an individual exercise.
///
/// Returns the created/edited [ExerciseModel] via `Navigator.pop(context, exercise)`.
class ExerciseEditorScreen extends StatefulWidget {
  /// If provided, the screen pre-fills for editing.
  final ExerciseModel? exercise;

  const ExerciseEditorScreen({super.key, this.exercise});

  @override
  State<ExerciseEditorScreen> createState() => _ExerciseEditorScreenState();
}

class _ExerciseEditorScreenState extends State<ExerciseEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _durationController;
  late final TextEditingController _repsController;
  late final TextEditingController _setsController;
  late final TextEditingController _caloriesController;

  late String _selectedMuscleGroup;
  late String _selectedDifficulty;

  bool get _isEditing => widget.exercise != null;

  static const _difficulties = ['Beginner', 'Intermediate', 'Advanced', 'Expert'];

  @override
  void initState() {
    super.initState();
    final e = widget.exercise;
    _nameController = TextEditingController(text: e?.name ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _durationController = TextEditingController(text: '${e?.duration ?? 45}');
    _repsController = TextEditingController(text: '${e?.reps ?? 12}');
    _setsController = TextEditingController(text: '${e?.sets ?? 3}');
    _caloriesController = TextEditingController(text: '${e?.calories ?? 15}');
    _selectedMuscleGroup = e?.muscleGroup ?? 'Chest';
    _selectedDifficulty = e?.difficulty ?? 'Intermediate';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _durationController.dispose();
    _repsController.dispose();
    _setsController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final exercise = ExerciseModel(
      id: widget.exercise?.id ?? 'custom_${const Uuid().v4()}',
      name: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? 'Custom exercise'
          : _descController.text.trim(),
      duration: int.tryParse(_durationController.text) ?? 45,
      reps: int.tryParse(_repsController.text) ?? 12,
      sets: int.tryParse(_setsController.text) ?? 3,
      calories: double.tryParse(_caloriesController.text) ?? 15.0,
      muscleGroup: _selectedMuscleGroup,
      difficulty: _selectedDifficulty,
      metValue: 5.0,
    );

    Navigator.pop(context, exercise);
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
          _isEditing ? 'Edit Exercise' : 'New Exercise',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
          ),
        ),
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.only(right: 16),
            onPressed: _save,
            child: Text(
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
            // ─── Name ───────────────────────────────────
            _sectionHeader('EXERCISE NAME', isDark),
            const SizedBox(height: 6),
            _iosTextField(
              controller: _nameController,
              placeholder: 'e.g. Bench Press',
              isDark: isDark,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),

            const SizedBox(height: 24),

            // ─── Description ────────────────────────────
            _sectionHeader('DESCRIPTION', isDark),
            const SizedBox(height: 6),
            _iosTextField(
              controller: _descController,
              placeholder: 'Optional description...',
              isDark: isDark,
              maxLines: 3,
            ),

            const SizedBox(height: 24),

            // ─── Muscle Group ───────────────────────────
            _sectionHeader('MUSCLE GROUP', isDark),
            const SizedBox(height: 6),
            _iosPicker(
              value: _selectedMuscleGroup,
              options: WgerApiService.muscleGroups
                  .where((g) => g != 'All')
                  .toList(),
              isDark: isDark,
              onChanged: (v) => setState(() => _selectedMuscleGroup = v),
            ),

            const SizedBox(height: 24),

            // ─── Difficulty ─────────────────────────────
            _sectionHeader('DIFFICULTY', isDark),
            const SizedBox(height: 6),
            _iosPicker(
              value: _selectedDifficulty,
              options: _difficulties,
              isDark: isDark,
              onChanged: (v) => setState(() => _selectedDifficulty = v),
            ),

            const SizedBox(height: 24),

            // ─── Numeric Fields ─────────────────────────
            _sectionHeader('DETAILS', isDark),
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
                  _numericRow('Duration (sec)', _durationController, isDark),
                  _divider(isDark),
                  _numericRow('Reps', _repsController, isDark),
                  _divider(isDark),
                  _numericRow('Sets', _setsController, isDark),
                  _divider(isDark),
                  _numericRow('Calories per set', _caloriesController, isDark),
                ],
              ),
            ),
          ],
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

  Widget _iosPicker({
    required String value,
    required List<String> options,
    required bool isDark,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onPressed: () {
          showCupertinoModalPopup(
            context: context,
            builder: (_) => _CupertinoPickerSheet(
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
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
              ),
            ),
            Icon(
              CupertinoIcons.chevron_down,
              size: 16,
              color: isDark ? AppColors.grey500 : AppColors.grey400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _numericRow(String label, TextEditingController controller, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          SizedBox(
            width: 80,
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Divider(
        height: 0.5,
        thickness: 0.5,
        color: isDark ? AppColors.iosSeparatorDark : AppColors.iosSeparator,
      ),
    );
  }
}

// ─── Cupertino-style picker bottom sheet ─────────────────────────────────────

class _CupertinoPickerSheet extends StatefulWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _CupertinoPickerSheet({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_CupertinoPickerSheet> createState() => _CupertinoPickerSheetState();
}

class _CupertinoPickerSheetState extends State<_CupertinoPickerSheet> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.options.indexOf(widget.selected);
    if (_selectedIndex < 0) _selectedIndex = 0;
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
                  widget.onSelected(widget.options[_selectedIndex]);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: FixedExtentScrollController(
                initialItem: _selectedIndex,
              ),
              magnification: 1.2,
              squeeze: 1.2,
              useMagnifier: true,
              itemExtent: 36,
              onSelectedItemChanged: (i) => _selectedIndex = i,
              children: widget.options.map((o) {
                return Center(
                  child: Text(
                    o,
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
