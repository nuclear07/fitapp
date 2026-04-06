import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:fitpro/core/constants/color_constants.dart';

/// Determines if the app should use iOS-style widgets.
bool get isIOS {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.iOS;
}

/// Adaptive switch that renders as CupertinoSwitch on iOS and Switch on other platforms.
class AdaptiveSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final Color? inactiveTrackColor;
  final bool enabled;

  const AdaptiveSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
    this.inactiveTrackColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildCupertinoSwitch(context);
    }
    return _buildMaterialSwitch(context);
  }

  Widget _buildCupertinoSwitch(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    
    return CupertinoSwitch(
      value: value,
      onChanged: enabled ? onChanged : null,
      activeTrackColor: activeColor ?? 
          (isDark ? AppColors.iosSystemGreenDark : AppColors.iosSystemGreen),
      trackColor: inactiveTrackColor ?? 
          (isDark ? AppColors.iosFillSecondaryDark : AppColors.iosFillSecondary),
    );
  }

  Widget _buildMaterialSwitch(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Switch(
      value: value,
      onChanged: enabled ? onChanged : null,
      activeColor: activeColor ?? 
          (isDark ? AppColors.primaryLight : AppColors.primary),
      inactiveTrackColor: inactiveTrackColor ?? 
          (isDark ? AppColors.grey700 : AppColors.grey300),
    );
  }
}

/// Adaptive checkbox that renders appropriately for each platform.
class AdaptiveCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final Color? activeColor;
  final bool enabled;

  const AdaptiveCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildCupertinoCheckbox(context);
    }
    return _buildMaterialCheckbox(context);
  }

  Widget _buildCupertinoCheckbox(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final color = activeColor ?? 
        (isDark ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue);
    
    return GestureDetector(
      onTap: enabled ? () => onChanged?.call(!value) : null,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: value ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: value
              ? null
              : Border.all(
                  color: isDark ? AppColors.grey600 : AppColors.grey400,
                  width: 2,
                ),
        ),
        child: value
            ? const Icon(
                CupertinoIcons.checkmark,
                size: 16,
                color: AppColors.white,
              )
            : null,
      ),
    );
  }

  Widget _buildMaterialCheckbox(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Checkbox(
      value: value,
      onChanged: enabled ? onChanged : null,
      activeColor: activeColor ?? 
          (isDark ? AppColors.primaryLight : AppColors.primary),
      checkColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

/// Adaptive radio button.
class AdaptiveRadio<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final ValueChanged<T?>? onChanged;
  final Color? activeColor;
  final bool enabled;

  const AdaptiveRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.activeColor,
    this.enabled = true,
  });

  bool get _isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildCupertinoRadio(context);
    }
    return _buildMaterialRadio(context);
  }

  Widget _buildCupertinoRadio(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final color = activeColor ?? 
        (isDark ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue);
    
    return GestureDetector(
      onTap: enabled ? () => onChanged?.call(value) : null,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isSelected ? color : Colors.transparent,
          border: _isSelected
              ? null
              : Border.all(
                  color: isDark ? AppColors.grey600 : AppColors.grey400,
                  width: 2,
                ),
        ),
        child: _isSelected
            ? const Center(
                child: Icon(
                  CupertinoIcons.checkmark,
                  size: 14,
                  color: AppColors.white,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildMaterialRadio(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Radio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: enabled ? onChanged : null,
      activeColor: activeColor ?? 
          (isDark ? AppColors.primaryLight : AppColors.primary),
    );
  }
}

/// Adaptive slider.
class AdaptiveSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final Color? activeColor;
  final bool enabled;

  const AdaptiveSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.onChanged,
    this.onChangeEnd,
    this.activeColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isIOS) {
      return _buildCupertinoSlider(context);
    }
    return _buildMaterialSlider(context);
  }

  Widget _buildCupertinoSlider(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    
    return CupertinoSlider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      onChanged: enabled ? onChanged : null,
      onChangeEnd: onChangeEnd,
      activeColor: activeColor ?? 
          (isDark ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue),
    );
  }

  Widget _buildMaterialSlider(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Slider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      onChanged: enabled ? onChanged : null,
      onChangeEnd: onChangeEnd,
      activeColor: activeColor ?? 
          (isDark ? AppColors.primaryLight : AppColors.primary),
      inactiveColor: isDark ? AppColors.grey700 : AppColors.grey300,
    );
  }
}
