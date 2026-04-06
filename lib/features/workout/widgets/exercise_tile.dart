import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/exercise_model.dart';


/// A flat list tile that displays an exercise with expand/collapse capability.
/// Designed to be placed inside an IOSGroupedCard.
class ExerciseTile extends StatefulWidget {
  final ExerciseModel exercise;
  final int index;
  final bool initiallyExpanded;
  final VoidCallback? onTap;

  const ExerciseTile({
    super.key,
    required this.exercise,
    required this.index,
    this.initiallyExpanded = false,
    this.onTap,
  });

  @override
  State<ExerciseTile> createState() => _ExerciseTileState();
}

class _ExerciseTileState extends State<ExerciseTile>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  late final AnimationController _controller;
  late final Animation<double> _heightFactor;
  late final Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: _isExpanded ? 1.0 : 0.0,
    );
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeInOut));
    _iconTurns = _controller.drive(Tween(begin: 0.0, end: 0.5)
        .chain(CurveTween(curve: Curves.easeInOut)));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  Color get _difficultyColor {
    switch (widget.exercise.difficulty.toLowerCase()) {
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

  String get _formatInfo {
    final ex = widget.exercise;
    if (ex.reps != null && ex.sets != null) {
      return '${ex.sets} × ${ex.reps} reps';
    }
    if (ex.reps != null) return '${ex.reps} reps';
    return '${ex.duration}s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final exercise = widget.exercise;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          children: [
            // Main Row
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _toggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    // Index number circle
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${widget.index + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Name + info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.iosLabelPrimaryDark
                                  : AppColors.iosLabelPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                _formatInfo,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.iosLabelSecondaryDark
                                      : AppColors.iosLabelSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '• ${exercise.muscleGroup}',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Difficulty indicator
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: _difficultyColor,
                        shape: BoxShape.circle,
                      ),
                    ),

                    // Expand icon
                    RotationTransition(
                      turns: _iconTurns,
                      child: Icon(
                        CupertinoIcons.chevron_down,
                        size: 18,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Expandable Content
            ClipRect(
              child: Align(
                heightFactor: _heightFactor.value,
                child: _ExpandedContent(exercise: exercise, isDark: isDark),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExpandedContent extends StatelessWidget {
  final ExerciseModel exercise;
  final bool isDark;

  const _ExpandedContent({required this.exercise, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(56, 0, 16, 16), // indented to align with text
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          if (exercise.description.isNotEmpty)
            Text(
              exercise.description,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          const SizedBox(height: 12),

          // Detail chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DetailChip(
                icon: CupertinoIcons.flame_fill,
                label: '${exercise.calories.toInt()} kcal',
              ),
              _DetailChip(
                icon: CupertinoIcons.timer,
                label: '${exercise.duration}s',
              ),
              if (exercise.reps != null)
                _DetailChip(
                  icon: CupertinoIcons.arrow_2_squarepath,
                  label: '${exercise.reps} reps',
                ),
              if (exercise.sets != null)
                _DetailChip(
                  icon: CupertinoIcons.square_stack_3d_up_fill,
                  label: '${exercise.sets} sets',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosFillTertiaryDark : AppColors.iosFillTertiary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
