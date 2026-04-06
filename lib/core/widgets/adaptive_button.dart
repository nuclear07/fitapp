import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/constants/radius_constants.dart';

/// Determines if the app should use iOS-style widgets.
/// Works on all platforms including web.
bool get isIOS {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.iOS;
}

/// Adaptive button that renders as Cupertino on iOS and Material on other platforms.
/// Automatically adapts to the platform while maintaining FitPro branding.
class AdaptiveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool isDestructive;
  final bool isFullWidth;
  final AdaptiveButtonStyle style;

  const AdaptiveButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isDestructive = false,
    this.isFullWidth = true,
    this.style = AdaptiveButtonStyle.filled,
  });

  /// Creates a primary filled button.
  const AdaptiveButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
  })  : isDestructive = false,
        style = AdaptiveButtonStyle.filled;

  /// Creates a secondary outlined button.
  const AdaptiveButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
  })  : isDestructive = false,
        style = AdaptiveButtonStyle.outlined;

  /// Creates a text-only button.
  const AdaptiveButton.text({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = false,
  })  : isDestructive = false,
        style = AdaptiveButtonStyle.text;

  /// Creates a destructive action button (red color).
  const AdaptiveButton.destructive({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
  })  : isDestructive = true,
        style = AdaptiveButtonStyle.filled;

  bool get _isEnabled => !isDisabled && !isLoading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildCupertinoButton(context);
    }
    return _buildMaterialButton(context);
  }

  Widget _buildCupertinoButton(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    
    Color backgroundColor;
    Color textColor;
    
    if (isDestructive) {
      backgroundColor = style == AdaptiveButtonStyle.filled 
          ? (isDark ? AppColors.iosSystemRedDark : AppColors.iosSystemRed)
          : Colors.transparent;
      textColor = style == AdaptiveButtonStyle.filled 
          ? AppColors.white 
          : (isDark ? AppColors.iosSystemRedDark : AppColors.iosSystemRed);
    } else {
      backgroundColor = style == AdaptiveButtonStyle.filled 
          ? (isDark ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue)
          : Colors.transparent;
      textColor = style == AdaptiveButtonStyle.filled 
          ? AppColors.white 
          : (isDark ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue);
    }

    final Widget child = isLoading
        ? const CupertinoActivityIndicator(color: AppColors.white)
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: textColor),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: _isEnabled ? textColor : textColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          );

    if (style == AdaptiveButtonStyle.text) {
      return CupertinoButton(
        onPressed: _isEnabled ? onPressed : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: child,
      );
    }

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: CupertinoButton(
        onPressed: _isEnabled ? onPressed : null,
        color: backgroundColor,
        disabledColor: backgroundColor.withValues(alpha: 0.5),
        borderRadius: AppRadius.buttonRadius,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: child,
      ),
    );
  }

  Widget _buildMaterialButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final Color primaryColor = isDestructive 
        ? AppColors.error 
        : (isDark ? AppColors.primaryLight : AppColors.primary);

    final Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                style == AdaptiveButtonStyle.filled ? AppColors.white : primaryColor,
              ),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final ButtonStyle buttonStyle;
    switch (style) {
      case AdaptiveButtonStyle.filled:
        buttonStyle = ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: primaryColor.withValues(alpha: 0.5),
          disabledForegroundColor: AppColors.white.withValues(alpha: 0.7),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        );
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: _isEnabled ? onPressed : null,
            style: buttonStyle,
            child: child,
          ),
        );

      case AdaptiveButtonStyle.outlined:
        buttonStyle = OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        );
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: OutlinedButton(
            onPressed: _isEnabled ? onPressed : null,
            style: buttonStyle,
            child: child,
          ),
        );

      case AdaptiveButtonStyle.text:
        return TextButton(
          onPressed: _isEnabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: primaryColor,
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          child: child,
        );
    }
  }
}

enum AdaptiveButtonStyle { filled, outlined, text }
