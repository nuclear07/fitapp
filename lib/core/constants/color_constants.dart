import 'package:flutter/material.dart';

/// Color palette for the FitPro application.
/// Uses a modern gradient fitness theme with energetic colors.
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5A52D5);
  static const Color primaryLight = Color(0xFF8B83FF);

  // Accent / Secondary
  static const Color accent = Color(0xFFFF6584);
  static const Color accentDark = Color(0xFFE84E6A);
  static const Color accentLight = Color(0xFFFF8FA6);

  // Gradient colors
  static const Color gradientStart = Color(0xFF6C63FF);
  static const Color gradientEnd = Color(0xFFFF6584);
  static const Color gradientGreen = Color(0xFF00C9A7);
  static const Color gradientOrange = Color(0xFFFFB347);

  // Semantic colors
  static const Color success = Color(0xFF00C9A7);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF4757);
  static const Color info = Color(0xFF54A0FF);

  // Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1A2E);
  static const Color grey100 = Color(0xFFF8F9FA);
  static const Color grey200 = Color(0xFFE9ECEF);
  static const Color grey300 = Color(0xFFDEE2E6);
  static const Color grey400 = Color(0xFFCED4DA);
  static const Color grey500 = Color(0xFFADB5BD);
  static const Color grey600 = Color(0xFF6C757D);
  static const Color grey700 = Color(0xFF495057);
  static const Color grey800 = Color(0xFF343A40);
  static const Color grey900 = Color(0xFF212529);

  // Background colors
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF16213E);
  static const Color cardDark = Color(0xFF0F3460);

  // Text colors
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6C757D);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFADB5BD);

  // Macro colors
  static const Color protein = Color(0xFFFF6584);
  static const Color carbs = Color(0xFF54A0FF);
  static const Color fat = Color(0xFFFFB347);

  // ─── iOS System Colors ──────────────────────────────────────────────────
  static const Color iosSystemBlue = Color(0xFF007AFF);
  static const Color iosSystemGreen = Color(0xFF34C759);
  static const Color iosSystemIndigo = Color(0xFF5856D6);
  static const Color iosSystemOrange = Color(0xFFFF9500);
  static const Color iosSystemPink = Color(0xFFFF2D55);
  static const Color iosSystemPurple = Color(0xFFAF52DE);
  static const Color iosSystemRed = Color(0xFFFF3B30);
  static const Color iosSystemTeal = Color(0xFF5AC8FA);
  static const Color iosSystemYellow = Color(0xFFFFCC00);

  // iOS System Colors - Dark Mode variants
  static const Color iosSystemBlueDark = Color(0xFF0A84FF);
  static const Color iosSystemGreenDark = Color(0xFF30D158);
  static const Color iosSystemIndigoDark = Color(0xFF5E5CE6);
  static const Color iosSystemOrangeDark = Color(0xFFFF9F0A);
  static const Color iosSystemPinkDark = Color(0xFFFF375F);
  static const Color iosSystemPurpleDark = Color(0xFFBF5AF2);
  static const Color iosSystemRedDark = Color(0xFFFF453A);
  static const Color iosSystemTealDark = Color(0xFF64D2FF);
  static const Color iosSystemYellowDark = Color(0xFFFFD60A);

  // ─── iOS Background Colors ──────────────────────────────────────────────
  static const Color iosBackgroundPrimary = Color(0xFFFFFFFF);
  static const Color iosBackgroundSecondary = Color(0xFFF2F2F7);
  static const Color iosBackgroundTertiary = Color(0xFFFFFFFF);
  static const Color iosGroupedBackground = Color(0xFFF2F2F7);
  static const Color iosGroupedBackgroundSecondary = Color(0xFFFFFFFF);

  // iOS Background Colors - Dark Mode
  static const Color iosBackgroundPrimaryDark = Color(0xFF000000);
  static const Color iosBackgroundSecondaryDark = Color(0xFF1C1C1E);
  static const Color iosBackgroundTertiaryDark = Color(0xFF2C2C2E);
  static const Color iosGroupedBackgroundDark = Color(0xFF000000);
  static const Color iosGroupedBackgroundSecondaryDark = Color(0xFF1C1C1E);

  // ─── iOS Label Colors ───────────────────────────────────────────────────
  static const Color iosLabelPrimary = Color(0xFF000000);
  static const Color iosLabelSecondary = Color(0x993C3C43); // 60% opacity
  static const Color iosLabelTertiary = Color(0x4D3C3C43);  // 30% opacity
  static const Color iosLabelQuaternary = Color(0x2E3C3C43); // 18% opacity

  // iOS Label Colors - Dark Mode
  static const Color iosLabelPrimaryDark = Color(0xFFFFFFFF);
  static const Color iosLabelSecondaryDark = Color(0x99EBEBF5); // 60% opacity
  static const Color iosLabelTertiaryDark = Color(0x4DEBEBF5);  // 30% opacity
  static const Color iosLabelQuaternaryDark = Color(0x29EBEBF5); // 16% opacity

  // ─── iOS Separator Colors ───────────────────────────────────────────────
  static const Color iosSeparator = Color(0x4A3C3C43); // ~29% opacity
  static const Color iosSeparatorDark = Color(0x99545458);
  static const Color iosOpaqueSeparator = Color(0xFFC6C6C8);
  static const Color iosOpaqueSeparatorDark = Color(0xFF38383A);

  // ─── iOS Fill Colors ────────────────────────────────────────────────────
  static const Color iosFillPrimary = Color(0x33787880); // 20% opacity
  static const Color iosFillSecondary = Color(0x29787880); // 16% opacity
  static const Color iosFillTertiary = Color(0x1F787880); // 12% opacity
  static const Color iosFillQuaternary = Color(0x14787880); // 8% opacity

  // iOS Fill Colors - Dark Mode
  static const Color iosFillPrimaryDark = Color(0x5C787880); // 36% opacity
  static const Color iosFillSecondaryDark = Color(0x52787880); // 32% opacity
  static const Color iosFillTertiaryDark = Color(0x3D787880); // 24% opacity
  static const Color iosFillQuaternaryDark = Color(0x2E787880); // 18% opacity

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6584),
    Color(0xFF00C9A7),
    Color(0xFFFFB347),
    Color(0xFF54A0FF),
    Color(0xFFA29BFE),
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF00C9A7), Color(0xFF00B4D8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFFB347), Color(0xFFFF6584)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // iOS-style subtle gradient
  static const LinearGradient iosCardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
