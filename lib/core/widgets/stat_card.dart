import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// Trend direction for the stat indicator arrow.
enum StatTrend { up, down, neutral }

/// A card widget for displaying a single statistic (e.g. calories, steps).
///
/// Comes in two sizes controlled by [isCompact]:
/// - **Expanded** (default): icon, title, large value, subtitle, and trend.
/// - **Compact**: smaller footprint suited for grid layouts.
class StatCard extends StatelessWidget {
  /// Short descriptor (e.g. "Calories Burned").
  final String title;

  /// Formatted value (e.g. "1 245").
  final String value;

  /// Secondary text below the value (e.g. "+12 % this week").
  final String? subtitle;

  /// Icon displayed in a tinted circle.
  final IconData icon;

  /// Background colour of the icon circle (defaults to [AppColors.primary]).
  final Color? iconBackgroundColor;

  /// Trend direction – renders a coloured arrow next to the subtitle.
  final StatTrend trend;

  /// Whether to render the compact variant.
  final bool isCompact;

  /// Tap callback.
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon = Icons.bar_chart_rounded,
    this.iconBackgroundColor,
    this.trend = StatTrend.neutral,
    this.isCompact = false,
    this.onTap,
  });

  // ─── Helpers ───────────────────────────────────────────────────────

  Color get _trendColor => switch (trend) {
        StatTrend.up => AppColors.success,
        StatTrend.down => AppColors.error,
        StatTrend.neutral => AppColors.grey500,
      };

  IconData get _trendIcon => switch (trend) {
        StatTrend.up => Icons.trending_up_rounded,
        StatTrend.down => Icons.trending_down_rounded,
        StatTrend.neutral => Icons.trending_flat_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return isCompact ? _buildCompact(context) : _buildExpanded(context);
  }

  // ─── Expanded variant ──────────────────────────────────────────────

  Widget _buildExpanded(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary;
    final iconBg =
        iconBackgroundColor ?? AppColors.primary.withValues(alpha: 0.12);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(16),
      elevation: isDark ? 0 : 2,
      shadowColor: AppColors.black.withValues(alpha: 0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon + title row
              Row(
                children: [
                  _IconCircle(icon: icon, background: iconBg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Value
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
              ),

              // Subtitle + trend
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(_trendIcon, size: 16, color: _trendColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        subtitle!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _trendColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─── Compact variant ───────────────────────────────────────────────

  Widget _buildCompact(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary;
    final iconBg =
        iconBackgroundColor ?? AppColors.primary.withValues(alpha: 0.12);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      elevation: isDark ? 0 : 1,
      shadowColor: AppColors.black.withValues(alpha: 0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _IconCircle(icon: icon, background: iconBg, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.iosLabelPrimaryDark
                            : AppColors.iosLabelPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trend != StatTrend.neutral)
                Icon(_trendIcon, size: 18, color: _trendColor),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// Internal icon with a rounded tinted background.
// ─────────────────────────────────────────────────────────────────────────────

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final Color background;
  final double size;

  const _IconCircle({
    required this.icon,
    required this.background,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        icon,
        size: size * 0.52,
        color: AppColors.primary,
      ),
    );
  }
}
