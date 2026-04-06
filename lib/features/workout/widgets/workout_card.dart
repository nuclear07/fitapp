import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/models/workout_model.dart';


/// Reusable card widget that displays a workout summary – flat iOS style.
class WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const WorkoutCard({
    super.key,
    required this.workout,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  IconData get _categoryIcon {
    switch (workout.category.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Image/Color block
            Container(
              height: 120,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(_categoryIcon, size: 40, color: Colors.white.withValues(alpha: 0.8)),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: onFavoriteToggle,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                          size: 18,
                          color: isFavorite ? AppColors.iosSystemRed : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (workout.isPremium)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.iosSystemOrange,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(CupertinoIcons.lock_fill, size: 10, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              'PRO',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        workout.category.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Info Row
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(CupertinoIcons.timer, size: 14, color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary),
                      const SizedBox(width: 4),
                      Text(
                        workout.durationMinutes.toTimeString,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(CupertinoIcons.flame_fill, size: 14, color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary),
                      const SizedBox(width: 4),
                      Text(
                        workout.estimatedCalories.toCalorieString,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        workout.difficulty.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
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
