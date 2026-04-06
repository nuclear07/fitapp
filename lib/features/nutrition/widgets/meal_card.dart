import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/models/meal_model.dart';

/// Meal card – flat iOS style row (parent IOSGroupedCard provides container).
class MealCard extends StatelessWidget {
  final MealModel meal;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const MealCard({
    super.key,
    required this.meal,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget row = CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Icon
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(_categoryIcon(),
                  color: AppColors.primary, size: 16),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.food.name,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${meal.food.servingSize} · P ${meal.totalProtein.toStringAsFixed(0)}g · C ${meal.totalCarbs.toStringAsFixed(0)}g · F ${meal.totalFats.toStringAsFixed(0)}g',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Calories
            Text(
              '${meal.totalCalories.toInt()} kcal',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );

    if (onDelete == null) return row;

    return Dismissible(
      key: ValueKey(meal.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.iosSystemRed.withValues(alpha: 0.12),
        child: Icon(CupertinoIcons.delete,
            color: AppColors.iosSystemRed, size: 20),
      ),
      confirmDismiss: (_) async {
        return await showCupertinoDialog<bool>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('Remove Meal'),
            content:
                Text('Delete "${meal.food.name}" from ${meal.category}?'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete?.call(),
      child: row,
    );
  }

  IconData _categoryIcon() {
    switch (meal.category) {
      case 'Breakfast':
        return CupertinoIcons.sun_max_fill;
      case 'Lunch':
        return CupertinoIcons.cloud_sun_fill;
      case 'Dinner':
        return CupertinoIcons.moon_fill;
      case 'Snacks':
        return CupertinoIcons.star_fill;
      default:
        return CupertinoIcons.circle_fill;
    }
  }
}
