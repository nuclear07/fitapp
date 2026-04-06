import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/constants/radius_constants.dart';
import 'package:fitpro/core/constants/spacing_constants.dart';

/// Determines if the app should use iOS-style widgets.
bool get isIOS {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.iOS;
}

/// Adaptive card container that follows platform design guidelines.
class AdaptiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool hasShadow;

  const AdaptiveCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.onTap,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildIOSCard(context);
    }
    return _buildMaterialCard(context);
  }

  Widget _buildIOSCard(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    
    final cardColor = backgroundColor ??
        (isDark ? AppColors.iosBackgroundSecondaryDark : AppColors.iosBackgroundPrimary);

    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: AppRadius.cardRadius,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
        child: child,
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card,
      );
    }
    return card;
  }

  Widget _buildMaterialCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final cardColor = backgroundColor ??
        (isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary);

    return Card(
      margin: margin ?? EdgeInsets.zero,
      color: cardColor,
      elevation: hasShadow ? (isDark ? 0 : 2) : 0,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardRadius,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
          child: child,
        ),
      ),
    );
  }
}

/// iOS-style grouped list section with header and items.
class AdaptiveGroupedList extends StatelessWidget {
  final String? header;
  final String? footer;
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;

  const AdaptiveGroupedList({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildIOSGroupedList(context);
    }
    return _buildMaterialGroupedList(context);
  }

  Widget _buildIOSGroupedList(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(horizontal: AppSpacing.screenMarginHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 6),
              child: Text(
                header!.toUpperCase(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: isDark 
                      ? AppColors.iosLabelSecondaryDark 
                      : AppColors.iosLabelSecondary,
                  letterSpacing: -0.08,
                ),
              ),
            ),
          ],
          Container(
            decoration: BoxDecoration(
              color: isDark 
                  ? AppColors.iosBackgroundSecondaryDark 
                  : AppColors.iosBackgroundPrimary,
              borderRadius: AppRadius.cardRadius,
            ),
            child: Column(
              children: _buildChildrenWithDividers(isDark),
            ),
          ),
          if (footer != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 6),
              child: Text(
                footer!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: isDark 
                      ? AppColors.iosLabelSecondaryDark 
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildChildrenWithDividers(bool isDark) {
    final List<Widget> result = [];
    for (int i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Divider(
              height: 0.5,
              thickness: 0.5,
              color: isDark ? AppColors.iosSeparatorDark : AppColors.iosSeparator,
            ),
          ),
        );
      }
    }
    return result;
  }

  Widget _buildMaterialGroupedList(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(horizontal: AppSpacing.screenMarginHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                header!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark 
                      ? AppColors.iosLabelSecondaryDark 
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ),
          ],
          Card(
            margin: EdgeInsets.zero,
            color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
            elevation: isDark ? 0 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.cardRadius,
            ),
            child: Column(
              children: children,
            ),
          ),
          if (footer != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8),
              child: Text(
                footer!,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark 
                      ? AppColors.iosLabelSecondaryDark 
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// iOS-style list tile for grouped lists.
class AdaptiveListTile extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? titleColor;

  const AdaptiveListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildIOSListTile(context);
    }
    return _buildMaterialListTile(context);
  }

  Widget _buildIOSListTile(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      color: titleColor ?? 
                          (isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary),
                      letterSpacing: -0.41,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark 
                            ? AppColors.iosLabelSecondaryDark 
                            : AppColors.iosLabelSecondary,
                        letterSpacing: -0.24,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (showChevron && onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: isDark ? AppColors.grey500 : AppColors.grey400,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialListTile(BuildContext context) {
    return ListTile(
      leading: leading,
      title: Text(
        title,
        style: TextStyle(color: titleColor),
      ),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing ?? (showChevron && onTap != null 
          ? const Icon(Icons.chevron_right, size: 24)
          : null),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
