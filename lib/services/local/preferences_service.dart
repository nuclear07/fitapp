import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service for managing app preferences using [SharedPreferences].
///
/// Handles all user-facing settings: theme, notifications, language,
/// onboarding, and remember-me state.
class PreferencesService {
  static const String _keyDarkMode = 'pref_dark_mode';
  static const String _keyNotificationsEnabled = 'pref_notifications_enabled';
  static const String _keyWorkoutReminder = 'pref_workout_reminder';
  static const String _keyWaterReminder = 'pref_water_reminder';
  static const String _keyReminderHour = 'pref_reminder_hour';
  static const String _keyReminderMinute = 'pref_reminder_minute';
  static const String _keyLanguage = 'pref_language';
  static const String _keyOnboardingCompleted = 'pref_onboarding_completed';
  static const String _keyRememberMe = 'pref_remember_me';
  static const String _keySavedEmail = 'pref_saved_email';
  static const String _keyUnitSystem = 'pref_unit_system'; // metric / imperial
  static const String _keyCalorieGoal = 'pref_calorie_goal';
  static const String _keyWaterGoalMl = 'pref_water_goal_ml';
  static const String _keyStepGoal = 'pref_step_goal';
  static const String _keyWeeklyWorkoutGoal = 'pref_weekly_workout_goal';
  static const String _keyUserId = 'pref_user_id';
  static const String _keyFirstLaunchDate = 'pref_first_launch_date';
  static const String _keyLastSyncTime = 'pref_last_sync_time';

  SharedPreferences? _prefs;

  /// Initialise the service. Must be called once before any other method.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    if (_prefs == null) {
      throw StateError('PreferencesService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ---------------------------------------------------------------------------
  // Theme
  // ---------------------------------------------------------------------------

  bool get isDarkMode => _p.getBool(_keyDarkMode) ?? false;

  Future<void> setDarkMode(bool value) => _p.setBool(_keyDarkMode, value);

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  bool get notificationsEnabled =>
      _p.getBool(_keyNotificationsEnabled) ?? true;

  Future<void> setNotificationsEnabled(bool value) =>
      _p.setBool(_keyNotificationsEnabled, value);

  bool get workoutReminderEnabled =>
      _p.getBool(_keyWorkoutReminder) ?? true;

  Future<void> setWorkoutReminderEnabled(bool value) =>
      _p.setBool(_keyWorkoutReminder, value);

  bool get waterReminderEnabled =>
      _p.getBool(_keyWaterReminder) ?? true;

  Future<void> setWaterReminderEnabled(bool value) =>
      _p.setBool(_keyWaterReminder, value);

  TimeOfDay get reminderTime => TimeOfDay(
        hour: _p.getInt(_keyReminderHour) ?? 8,
        minute: _p.getInt(_keyReminderMinute) ?? 0,
      );

  Future<void> setReminderTime(TimeOfDay time) async {
    await _p.setInt(_keyReminderHour, time.hour);
    await _p.setInt(_keyReminderMinute, time.minute);
  }

  // ---------------------------------------------------------------------------
  // Language
  // ---------------------------------------------------------------------------

  String get language => _p.getString(_keyLanguage) ?? 'en';

  Future<void> setLanguage(String languageCode) =>
      _p.setString(_keyLanguage, languageCode);

  Locale get locale => Locale(language);

  // ---------------------------------------------------------------------------
  // Onboarding
  // ---------------------------------------------------------------------------

  bool get isOnboardingCompleted =>
      _p.getBool(_keyOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _p.setBool(_keyOnboardingCompleted, value);

  // ---------------------------------------------------------------------------
  // Remember Me
  // ---------------------------------------------------------------------------

  bool get rememberMe => _p.getBool(_keyRememberMe) ?? false;

  Future<void> setRememberMe(bool value) =>
      _p.setBool(_keyRememberMe, value);

  String? get savedEmail => _p.getString(_keySavedEmail);

  Future<void> setSavedEmail(String? email) async {
    if (email == null) {
      await _p.remove(_keySavedEmail);
    } else {
      await _p.setString(_keySavedEmail, email);
    }
  }

  // ---------------------------------------------------------------------------
  // Unit System
  // ---------------------------------------------------------------------------

  /// Returns `'metric'` or `'imperial'`.
  String get unitSystem => _p.getString(_keyUnitSystem) ?? 'metric';

  Future<void> setUnitSystem(String system) =>
      _p.setString(_keyUnitSystem, system);

  bool get isMetric => unitSystem == 'metric';

  // ---------------------------------------------------------------------------
  // Fitness Goals
  // ---------------------------------------------------------------------------

  int get dailyCalorieGoal => _p.getInt(_keyCalorieGoal) ?? 2000;

  Future<void> setDailyCalorieGoal(int calories) =>
      _p.setInt(_keyCalorieGoal, calories);

  double get dailyWaterGoalMl =>
      _p.getDouble(_keyWaterGoalMl) ?? 2500.0;

  Future<void> setDailyWaterGoalMl(double ml) =>
      _p.setDouble(_keyWaterGoalMl, ml);

  int get dailyStepGoal => _p.getInt(_keyStepGoal) ?? 10000;

  Future<void> setDailyStepGoal(int steps) =>
      _p.setInt(_keyStepGoal, steps);

  int get weeklyWorkoutGoal => _p.getInt(_keyWeeklyWorkoutGoal) ?? 4;

  Future<void> setWeeklyWorkoutGoal(int count) =>
      _p.setInt(_keyWeeklyWorkoutGoal, count);

  // ---------------------------------------------------------------------------
  // User ID (for quick re-login checks)
  // ---------------------------------------------------------------------------

  String? get userId => _p.getString(_keyUserId);

  Future<void> setUserId(String? id) async {
    if (id == null) {
      await _p.remove(_keyUserId);
    } else {
      await _p.setString(_keyUserId, id);
    }
  }

  // ---------------------------------------------------------------------------
  // Timestamps
  // ---------------------------------------------------------------------------

  DateTime? get firstLaunchDate {
    final ms = _p.getInt(_keyFirstLaunchDate);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  Future<void> recordFirstLaunch() async {
    if (firstLaunchDate != null) return; // Already set.
    await _p.setInt(
        _keyFirstLaunchDate, DateTime.now().millisecondsSinceEpoch);
  }

  DateTime? get lastSyncTime {
    final ms = _p.getInt(_keyLastSyncTime);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  Future<void> recordSync() =>
      _p.setInt(_keyLastSyncTime, DateTime.now().millisecondsSinceEpoch);

  // ---------------------------------------------------------------------------
  // Bulk / Reset
  // ---------------------------------------------------------------------------

  /// Clears all preferences (e.g. on account deletion or full reset).
  Future<void> clearAll() => _p.clear();

  /// Clears session-specific data while keeping general preferences.
  Future<void> clearSession() async {
    await _p.remove(_keyUserId);
    await _p.remove(_keySavedEmail);
    await _p.remove(_keyLastSyncTime);
  }
}

// ---------------------------------------------------------------------------
// Riverpod Providers
// ---------------------------------------------------------------------------

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});

/// Convenience provider for dark mode state.
final darkModePreferenceProvider = Provider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isDarkMode;
});
