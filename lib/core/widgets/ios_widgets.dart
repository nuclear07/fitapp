import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared iOS-style widget primitives used across every main tab screen.
// Mirrors the design language of profile_screen.dart.
// ─────────────────────────────────────────────────────────────────────────────

/// Gray uppercase section header — e.g. "WORKOUTS", "TODAY"
class IOSSectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const IOSSectionHeader(this.title, {required this.isDark, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.08,
          color: isDark ? AppColors.grey500 : AppColors.grey600,
        ),
      ),
    );
  }
}

/// White/dark rounded card grouping — identical to iOS Settings groups
class IOSGroupedCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  final EdgeInsets margin;

  const IOSGroupedCard({
    required this.children,
    required this.isDark,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosBackgroundSecondaryDark : AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// Thin hairline divider inset from the left icon column
class IOSInsetDivider extends StatelessWidget {
  final bool isDark;
  final double leftInset;

  const IOSInsetDivider({required this.isDark, this.leftInset = 16, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: leftInset),
      child: Divider(
        height: 0.5,
        thickness: 0.5,
        color: isDark ? AppColors.iosOpaqueSeparatorDark : AppColors.iosOpaqueSeparator,
      ),
    );
  }
}

/// A tappable row with an optional leading icon box, title, and chevron.
class IOSNavRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final Widget? leading;
  final String title;
  final Color? titleColor;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
  final bool isDark;

  const IOSNavRow({
    this.icon,
    this.iconColor,
    this.leading,
    required this.title,
    this.titleColor,
    this.trailing,
    this.showChevron = true,
    this.onTap,
    required this.isDark,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveText = titleColor ??
        (isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary);

    Widget? leadingWidget = leading;
    if (leadingWidget == null && icon != null) {
      leadingWidget = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: iconColor ?? AppColors.primary,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      );
    }

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            if (leadingWidget != null) ...[
              leadingWidget,
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: effectiveText,
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.chevron_right,
                size: 15,
                color: isDark ? AppColors.grey600 : AppColors.grey400,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A stat cell used inside a horizontal stats strip.
class IOSStatCell extends StatelessWidget {
  final String value;
  final String label;
  final bool isDark;

  const IOSStatCell({
    required this.value,
    required this.label,
    required this.isDark,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A thin vertical line used between stat cells.
class IOSStatDivider extends StatelessWidget {
  final bool isDark;
  const IOSStatDivider({required this.isDark, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      width: 0.5,
      color: isDark ? AppColors.grey700 : AppColors.grey300,
    );
  }
}

/// CupertinoSwitch row with a coloured icon box.
class IOSToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  const IOSToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.isDark,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
              ),
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
