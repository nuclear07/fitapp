import 'package:flutter/material.dart';

/// Border radius constants following iOS Human Interface Guidelines.
/// Provides consistent corner radius values throughout the app.
class AppRadius {
  AppRadius._();

  // ─── Base Radius Values ─────────────────────────────────────────────────
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 28.0;

  // ─── iOS Component-specific Radii ───────────────────────────────────────
  static const double button = 10.0;
  static const double card = 10.0;
  static const double searchBar = 10.0;
  static const double textField = 10.0;
  static const double sheet = 14.0;
  static const double modal = 14.0;
  static const double chip = 20.0;
  static const double avatar = 50.0; // Circular
  static const double fullCircle = 999.0;

  // ─── BorderRadius Helpers ───────────────────────────────────────────────
  static BorderRadius get none => BorderRadius.zero;
  
  static BorderRadius get xsAll => BorderRadius.circular(xs);
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get xxlAll => BorderRadius.circular(xxl);

  // ─── Component BorderRadius ─────────────────────────────────────────────
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get searchBarRadius => BorderRadius.circular(searchBar);
  static BorderRadius get textFieldRadius => BorderRadius.circular(textField);
  static BorderRadius get sheetRadius => BorderRadius.circular(sheet);
  static BorderRadius get modalRadius => BorderRadius.circular(modal);
  static BorderRadius get chipRadius => BorderRadius.circular(chip);
  static BorderRadius get circular => BorderRadius.circular(fullCircle);

  // ─── Top-only BorderRadius (for bottom sheets, modals) ──────────────────
  static BorderRadius get sheetTop => const BorderRadius.vertical(
        top: Radius.circular(sheet),
      );

  static BorderRadius get modalTop => const BorderRadius.vertical(
        top: Radius.circular(modal),
      );

  static BorderRadius get lgTop => const BorderRadius.vertical(
        top: Radius.circular(lg),
      );

  // ─── Bottom-only BorderRadius ───────────────────────────────────────────
  static BorderRadius get cardBottom => const BorderRadius.vertical(
        bottom: Radius.circular(card),
      );
}
