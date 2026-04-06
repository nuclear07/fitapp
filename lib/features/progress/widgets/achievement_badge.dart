import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/models/achievement_model.dart';

/// Achievement badge – flat iOS minimalist style.
class AchievementBadge extends StatelessWidget {
  final AchievementModel achievement;
  final double progress;
  final VoidCallback? onTap;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.progress = 0.0,
    this.onTap,
  });

  IconData get _icon {
    const map = <String, IconData>{
      'fitness_center': CupertinoIcons.sportscourt,
      'local_fire_department': CupertinoIcons.flame_fill,
      'emoji_events': CupertinoIcons.rosette,
      'military_tech': CupertinoIcons.star_circle_fill,
      'whatshot': CupertinoIcons.flame,
      'bolt': CupertinoIcons.bolt_fill,
      'water_drop': CupertinoIcons.drop_fill,
      'star': CupertinoIcons.star_fill,
    };
    return map[achievement.iconName] ?? CupertinoIcons.star_fill;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unlocked = achievement.isUnlocked;

    return GestureDetector(
      onTap: onTap ?? () => _showDetailDialog(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Badge circle
          CircularPercentIndicator(
            radius: 32,
            lineWidth: 3,
            percent: unlocked ? 1.0 : progress.clamp(0.0, 1.0),
            backgroundColor: isDark
                ? AppColors.iosFillTertiaryDark
                : AppColors.iosFillTertiary,
            progressColor: unlocked
                ? AppColors.iosSystemGreen
                : AppColors.primary,
            circularStrokeCap: CircularStrokeCap.round,
            center: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: unlocked
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.iosFillTertiaryDark
                        : AppColors.iosFillTertiary),
              ),
              child: Icon(
                _icon,
                size: 22,
                color: unlocked
                    ? Colors.white
                    : (isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Title
          SizedBox(
            width: 80,
            child: Text(
              achievement.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: unlocked
                    ? (isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary)
                    : (isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unlocked = achievement.isUnlocked;

    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(achievement.title),
        content: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: unlocked
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.iosFillTertiaryDark
                        : AppColors.iosFillTertiary),
              ),
              child: Icon(
                _icon,
                size: 30,
                color: unlocked
                    ? Colors.white
                    : AppColors.iosLabelSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              achievement.description,
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            if (!unlocked) ...[
              const SizedBox(height: 12),
              LinearPercentIndicator(
                lineHeight: 5,
                percent: progress.clamp(0.0, 1.0),
                backgroundColor: isDark
                    ? AppColors.iosFillTertiaryDark
                    : AppColors.iosFillTertiary,
                progressColor: AppColors.primary,
                barRadius: const Radius.circular(3),
              ),
              const SizedBox(height: 6),
              Text(
                '${(progress * 100).toInt()}% complete',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (unlocked) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.checkmark_circle_fill,
                      color: AppColors.iosSystemGreen, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Unlocked!',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iosSystemGreen,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
