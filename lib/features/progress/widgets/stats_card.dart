import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';

/// A 2×2 grid of animated stat items showing workout count, calories burned,
/// streak days, and total hours.
class ProgressStatsCard extends StatelessWidget {
  final int workoutCount;
  final int caloriesBurned;
  final int streakDays;
  final double totalHours;

  const ProgressStatsCard({
    super.key,
    this.workoutCount = 0,
    this.caloriesBurned = 0,
    this.streakDays = 0,
    this.totalHours = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = [
      _StatItem(
        icon: Icons.fitness_center_rounded,
        value: workoutCount.toString(),
        label: 'Workouts',
        color: AppColors.primary,
        isDark: isDark,
      ),
      _StatItem(
        icon: Icons.local_fire_department_rounded,
        value: _formatNumber(caloriesBurned),
        label: 'Calories',
        color: AppColors.accent,
        isDark: isDark,
      ),
      _StatItem(
        icon: Icons.bolt_rounded,
        value: streakDays.toString(),
        label: 'Day Streak',
        color: AppColors.warning,
        isDark: isDark,
      ),
      _StatItem(
        icon: Icons.timer_rounded,
        value: totalHours.toStringAsFixed(1),
        label: 'Hours',
        color: AppColors.success,
        isDark: isDark,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: items,
    );
  }

  String _formatNumber(int n) {
    if (n >= 10000) return '${(n / 1000).toStringAsFixed(1)}k';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

// ─── Single stat item ───────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isDark;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosFillTertiaryDark : AppColors.iosFillTertiary,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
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
