import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

/// iOS-style Cupertino theme configuration for FitPro.
/// Follows Apple's Human Interface Guidelines.
class IOSTheme {
  IOSTheme._();

  // ─── Light Theme ────────────────────────────────────────────────────────
  static CupertinoThemeData get lightTheme => const CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.iosSystemBlue,
        primaryContrastingColor: AppColors.white,
        scaffoldBackgroundColor: AppColors.iosGroupedBackground,
        barBackgroundColor: Color(0xF0F9F9F9), // Slightly transparent
        textTheme: CupertinoTextThemeData(
          primaryColor: AppColors.iosLabelPrimary,
          textStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimary,
            letterSpacing: -0.41,
          ),
          actionTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosSystemBlue,
            letterSpacing: -0.41,
          ),
          navTitleTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.iosLabelPrimary,
            letterSpacing: -0.41,
          ),
          navLargeTitleTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.iosLabelPrimary,
            letterSpacing: 0.37,
          ),
          tabLabelTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.iosLabelSecondary,
          ),
          navActionTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosSystemBlue,
            letterSpacing: -0.41,
          ),
          pickerTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 21,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimary,
            letterSpacing: -0.41,
          ),
          dateTimePickerTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 21,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimary,
            letterSpacing: -0.41,
          ),
        ),
      );

  // ─── Dark Theme ─────────────────────────────────────────────────────────
  static CupertinoThemeData get darkTheme => const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.iosSystemBlueDark,
        primaryContrastingColor: AppColors.white,
        scaffoldBackgroundColor: AppColors.iosGroupedBackgroundDark,
        barBackgroundColor: Color(0xF01C1C1E), // Slightly transparent dark
        textTheme: CupertinoTextThemeData(
          primaryColor: AppColors.iosLabelPrimaryDark,
          textStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimaryDark,
            letterSpacing: -0.41,
          ),
          actionTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosSystemBlueDark,
            letterSpacing: -0.41,
          ),
          navTitleTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.iosLabelPrimaryDark,
            letterSpacing: -0.41,
          ),
          navLargeTitleTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.iosLabelPrimaryDark,
            letterSpacing: 0.37,
          ),
          tabLabelTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.iosLabelSecondaryDark,
          ),
          navActionTextStyle: TextStyle(
            fontFamily: '.SF Pro Text',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iosSystemBlueDark,
            letterSpacing: -0.41,
          ),
          pickerTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 21,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimaryDark,
            letterSpacing: -0.41,
          ),
          dateTimePickerTextStyle: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 21,
            fontWeight: FontWeight.w400,
            color: AppColors.iosLabelPrimaryDark,
            letterSpacing: -0.41,
          ),
        ),
      );
}

/// iOS Typography following Apple Human Interface Guidelines.
/// Uses SF Pro font family with iOS-specific sizing and weights.
class IOSTextStyles {
  IOSTextStyles._();

  // ─── Large Title: 34pt Bold ─────────────────────────────────────────────
  static const TextStyle largeTitle = TextStyle(
    fontFamily: '.SF Pro Display',
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
    height: 1.21,
  );

  // ─── Title 1: 28pt Regular ──────────────────────────────────────────────
  static const TextStyle title1 = TextStyle(
    fontFamily: '.SF Pro Display',
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.36,
    height: 1.21,
  );

  // ─── Title 2: 22pt Regular ──────────────────────────────────────────────
  static const TextStyle title2 = TextStyle(
    fontFamily: '.SF Pro Display',
    fontSize: 22,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.35,
    height: 1.27,
  );

  // ─── Title 3: 20pt Regular ──────────────────────────────────────────────
  static const TextStyle title3 = TextStyle(
    fontFamily: '.SF Pro Display',
    fontSize: 20,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.38,
    height: 1.25,
  );

  // ─── Headline: 17pt Semibold ────────────────────────────────────────────
  static const TextStyle headline = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.41,
    height: 1.29,
  );

  // ─── Body: 17pt Regular ─────────────────────────────────────────────────
  static const TextStyle body = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.41,
    height: 1.29,
  );

  // ─── Callout: 16pt Regular ──────────────────────────────────────────────
  static const TextStyle callout = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.32,
    height: 1.31,
  );

  // ─── Subheadline: 15pt Regular ──────────────────────────────────────────
  static const TextStyle subheadline = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.24,
    height: 1.33,
  );

  // ─── Footnote: 13pt Regular ─────────────────────────────────────────────
  static const TextStyle footnote = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.08,
    height: 1.38,
  );

  // ─── Caption 1: 12pt Regular ────────────────────────────────────────────
  static const TextStyle caption1 = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.33,
  );

  // ─── Caption 2: 11pt Regular ────────────────────────────────────────────
  static const TextStyle caption2 = TextStyle(
    fontFamily: '.SF Pro Text',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.07,
    height: 1.18,
  );

  // ─── Bold Variants ──────────────────────────────────────────────────────
  static TextStyle get title1Bold => title1.copyWith(fontWeight: FontWeight.w700);
  static TextStyle get title2Bold => title2.copyWith(fontWeight: FontWeight.w700);
  static TextStyle get title3Semibold => title3.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get bodyBold => body.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get calloutSemibold => callout.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get subheadlineSemibold => subheadline.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get footnoteSemibold => footnote.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get caption1Medium => caption1.copyWith(fontWeight: FontWeight.w500);
  static TextStyle get caption2Medium => caption2.copyWith(fontWeight: FontWeight.w500);
}

/// Extension to easily apply iOS colors based on brightness
extension IOSColorsExtension on BuildContext {
  bool get isIOSDarkMode => CupertinoTheme.brightnessOf(this) == Brightness.dark;

  Color get iosSystemBlue => isIOSDarkMode ? AppColors.iosSystemBlueDark : AppColors.iosSystemBlue;
  Color get iosSystemGreen => isIOSDarkMode ? AppColors.iosSystemGreenDark : AppColors.iosSystemGreen;
  Color get iosSystemRed => isIOSDarkMode ? AppColors.iosSystemRedDark : AppColors.iosSystemRed;
  Color get iosSystemOrange => isIOSDarkMode ? AppColors.iosSystemOrangeDark : AppColors.iosSystemOrange;
  Color get iosSystemYellow => isIOSDarkMode ? AppColors.iosSystemYellowDark : AppColors.iosSystemYellow;
  Color get iosSystemPink => isIOSDarkMode ? AppColors.iosSystemPinkDark : AppColors.iosSystemPink;
  Color get iosSystemPurple => isIOSDarkMode ? AppColors.iosSystemPurpleDark : AppColors.iosSystemPurple;
  Color get iosSystemTeal => isIOSDarkMode ? AppColors.iosSystemTealDark : AppColors.iosSystemTeal;
  Color get iosSystemIndigo => isIOSDarkMode ? AppColors.iosSystemIndigoDark : AppColors.iosSystemIndigo;

  Color get iosBackgroundPrimary => isIOSDarkMode ? AppColors.iosBackgroundPrimaryDark : AppColors.iosBackgroundPrimary;
  Color get iosBackgroundSecondary => isIOSDarkMode ? AppColors.iosBackgroundSecondaryDark : AppColors.iosBackgroundSecondary;
  Color get iosGroupedBackground => isIOSDarkMode ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground;
  
  Color get iosLabelPrimary => isIOSDarkMode ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary;
  Color get iosLabelSecondary => isIOSDarkMode ? AppColors.iosLabelSecondaryDark : AppColors.iosLabelSecondary;
  Color get iosLabelTertiary => isIOSDarkMode ? AppColors.iosLabelTertiaryDark : AppColors.iosLabelTertiary;
  
  Color get iosSeparator => isIOSDarkMode ? AppColors.iosSeparatorDark : AppColors.iosSeparator;
  Color get iosFillPrimary => isIOSDarkMode ? AppColors.iosFillPrimaryDark : AppColors.iosFillPrimary;
}
