import 'package:flutter/material.dart';

/// Spacing constants following iOS Human Interface Guidelines.
/// Provides consistent spacing values throughout the app.
class AppSpacing {
  AppSpacing._();

  // ─── Base Spacing Values ────────────────────────────────────────────────
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  // ─── iOS Standard Margins ───────────────────────────────────────────────
  static const double screenMarginHorizontal = 16.0;
  static const double screenMarginVertical = 20.0;
  static const double cardPadding = 16.0;
  static const double listItemSpacing = 12.0;
  static const double sectionSpacing = 35.0;
  static const double groupedListHeaderSpacing = 6.0;

  // ─── Content Spacing ────────────────────────────────────────────────────
  static const double iconTextGap = 8.0;
  static const double labelInputGap = 6.0;
  static const double buttonSpacing = 12.0;
  static const double chipSpacing = 8.0;

  // ─── Safe Area Additions ────────────────────────────────────────────────
  static const double bottomNavHeight = 83.0;
  static const double bottomSafeAreaPadding = 34.0;

  // ─── EdgeInsets Helpers ─────────────────────────────────────────────────
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenMarginHorizontal,
    vertical: screenMarginVertical,
  );

  static const EdgeInsets cardMargin = EdgeInsets.symmetric(
    horizontal: screenMarginHorizontal,
    vertical: sm,
  );

  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: listItemSpacing,
  );

  static const EdgeInsets sectionPadding = EdgeInsets.only(
    top: sectionSpacing,
    bottom: md,
  );

  /// Vertical spacing widgets
  static const SizedBox verticalXs = SizedBox(height: xs);
  static const SizedBox verticalSm = SizedBox(height: sm);
  static const SizedBox verticalMd = SizedBox(height: md);
  static const SizedBox verticalLg = SizedBox(height: lg);
  static const SizedBox verticalXl = SizedBox(height: xl);
  static const SizedBox verticalXxl = SizedBox(height: xxl);

  /// Horizontal spacing widgets
  static const SizedBox horizontalXs = SizedBox(width: xs);
  static const SizedBox horizontalSm = SizedBox(width: sm);
  static const SizedBox horizontalMd = SizedBox(width: md);
  static const SizedBox horizontalLg = SizedBox(width: lg);
  static const SizedBox horizontalXl = SizedBox(width: xl);
}
