import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local caching service built on Hive for offline-first data access.
///
/// Caches workouts, nutrition data, user profiles, and other frequently
/// accessed data so the app remains responsive without network calls.
class HiveService {
  static const String _workoutBoxName = 'workouts_cache';
  static const String _exerciseBoxName = 'exercises_cache';
  static const String _nutritionBoxName = 'nutrition_cache';
  static const String _foodBoxName = 'food_cache';
  static const String _userBoxName = 'user_cache';
  static const String _progressBoxName = 'progress_cache';
  static const String _sessionBoxName = 'sessions_cache';
  static const String _generalBoxName = 'general_cache';

  bool _isInitialized = false;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  /// Initialize Hive and open all required boxes.
  ///
  /// Pass [skipHiveInit] = true when `Hive.initFlutter()` has already been
  /// called (e.g. in main.dart) to avoid double-initialisation on web.
  Future<void> init({bool skipHiveInit = false}) async {
    if (_isInitialized) return;
    if (!skipHiveInit) await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(_workoutBoxName),
      Hive.openBox<String>(_exerciseBoxName),
      Hive.openBox<String>(_nutritionBoxName),
      Hive.openBox<String>(_foodBoxName),
      Hive.openBox<String>(_userBoxName),
      Hive.openBox<String>(_progressBoxName),
      Hive.openBox<String>(_sessionBoxName),
      Hive.openBox<String>(_generalBoxName),
    ]);
    _isInitialized = true;
  }

  /// Ensures all boxes are open. Throws if [init] hasn't been called.
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('HiveService not initialized. Call init() first.');
    }
  }

  // ---------------------------------------------------------------------------
  // WORKOUT caching
  // ---------------------------------------------------------------------------

  /// Caches a list of workouts (as JSON-encoded maps).
  Future<void> cacheWorkouts(List<Map<String, dynamic>> workouts) async {
    _ensureInitialized();
    final box = Hive.box<String>(_workoutBoxName);
    await box.clear();
    for (final workout in workouts) {
      final id = workout['id'] as String? ?? workout['name'] ?? '';
      await box.put(id, jsonEncode(workout));
    }
  }

  /// Caches a single workout.
  Future<void> cacheWorkout(String id, Map<String, dynamic> workout) async {
    _ensureInitialized();
    final box = Hive.box<String>(_workoutBoxName);
    await box.put(id, jsonEncode(workout));
  }

  /// Returns all cached workouts.
  List<Map<String, dynamic>> getCachedWorkouts() {
    _ensureInitialized();
    final box = Hive.box<String>(_workoutBoxName);
    return box.values
        .map((json) => jsonDecode(json) as Map<String, dynamic>)
        .toList();
  }

  /// Returns a single cached workout by [id], or null.
  Map<String, dynamic>? getCachedWorkout(String id) {
    _ensureInitialized();
    final box = Hive.box<String>(_workoutBoxName);
    final json = box.get(id);
    return json != null ? jsonDecode(json) as Map<String, dynamic> : null;
  }

  /// Removes a cached workout.
  Future<void> removeCachedWorkout(String id) async {
    _ensureInitialized();
    await Hive.box<String>(_workoutBoxName).delete(id);
  }

  // ---------------------------------------------------------------------------
  // EXERCISE caching
  // ---------------------------------------------------------------------------

  Future<void> cacheExercises(List<Map<String, dynamic>> exercises) async {
    _ensureInitialized();
    final box = Hive.box<String>(_exerciseBoxName);
    await box.clear();
    for (final ex in exercises) {
      final id = ex['id'] as String? ?? '';
      await box.put(id, jsonEncode(ex));
    }
  }

  Future<void> cacheExercise(String id, Map<String, dynamic> exercise) async {
    _ensureInitialized();
    await Hive.box<String>(_exerciseBoxName).put(id, jsonEncode(exercise));
  }

  List<Map<String, dynamic>> getCachedExercises() {
    _ensureInitialized();
    return Hive.box<String>(_exerciseBoxName)
        .values
        .map((json) => jsonDecode(json) as Map<String, dynamic>)
        .toList();
  }

  Map<String, dynamic>? getCachedExercise(String id) {
    _ensureInitialized();
    final json = Hive.box<String>(_exerciseBoxName).get(id);
    return json != null ? jsonDecode(json) as Map<String, dynamic> : null;
  }

  // ---------------------------------------------------------------------------
  // NUTRITION / MEALS caching
  // ---------------------------------------------------------------------------

  Future<void> cacheMeals(String dateKey, List<Map<String, dynamic>> meals) async {
    _ensureInitialized();
    final box = Hive.box<String>(_nutritionBoxName);
    await box.put(dateKey, jsonEncode(meals));
  }

  List<Map<String, dynamic>> getCachedMeals(String dateKey) {
    _ensureInitialized();
    final box = Hive.box<String>(_nutritionBoxName);
    final json = box.get(dateKey);
    if (json == null) return [];
    return (jsonDecode(json) as List).cast<Map<String, dynamic>>();
  }

  Future<void> clearMealCache() async {
    _ensureInitialized();
    await Hive.box<String>(_nutritionBoxName).clear();
  }

  // ---------------------------------------------------------------------------
  // FOOD items caching
  // ---------------------------------------------------------------------------

  Future<void> cacheFoodItems(List<Map<String, dynamic>> items) async {
    _ensureInitialized();
    final box = Hive.box<String>(_foodBoxName);
    await box.clear();
    for (final item in items) {
      final id = item['id'] as String? ?? '';
      await box.put(id, jsonEncode(item));
    }
  }

  List<Map<String, dynamic>> getCachedFoodItems() {
    _ensureInitialized();
    return Hive.box<String>(_foodBoxName)
        .values
        .map((json) => jsonDecode(json) as Map<String, dynamic>)
        .toList();
  }

  Map<String, dynamic>? getCachedFoodItem(String id) {
    _ensureInitialized();
    final json = Hive.box<String>(_foodBoxName).get(id);
    return json != null ? jsonDecode(json) as Map<String, dynamic> : null;
  }

  // ---------------------------------------------------------------------------
  // USER cache
  // ---------------------------------------------------------------------------

  Future<void> cacheUserProfile(String userId, Map<String, dynamic> profile) async {
    _ensureInitialized();
    await Hive.box<String>(_userBoxName).put(userId, jsonEncode(profile));
  }

  Map<String, dynamic>? getCachedUserProfile(String userId) {
    _ensureInitialized();
    final json = Hive.box<String>(_userBoxName).get(userId);
    return json != null ? jsonDecode(json) as Map<String, dynamic> : null;
  }

  Future<void> clearUserCache() async {
    _ensureInitialized();
    await Hive.box<String>(_userBoxName).clear();
  }

  // ---------------------------------------------------------------------------
  // PROGRESS cache
  // ---------------------------------------------------------------------------

  Future<void> cacheProgressEntries(
      String userId, List<Map<String, dynamic>> entries) async {
    _ensureInitialized();
    await Hive.box<String>(_progressBoxName).put(userId, jsonEncode(entries));
  }

  List<Map<String, dynamic>> getCachedProgressEntries(String userId) {
    _ensureInitialized();
    final json = Hive.box<String>(_progressBoxName).get(userId);
    if (json == null) return [];
    return (jsonDecode(json) as List).cast<Map<String, dynamic>>();
  }

  // ---------------------------------------------------------------------------
  // WORKOUT SESSION cache
  // ---------------------------------------------------------------------------

  Future<void> cacheWorkoutSessions(
      String userId, List<Map<String, dynamic>> sessions) async {
    _ensureInitialized();
    await Hive.box<String>(_sessionBoxName).put(userId, jsonEncode(sessions));
  }

  List<Map<String, dynamic>> getCachedWorkoutSessions(String userId) {
    _ensureInitialized();
    final json = Hive.box<String>(_sessionBoxName).get(userId);
    if (json == null) return [];
    return (jsonDecode(json) as List).cast<Map<String, dynamic>>();
  }

  // ---------------------------------------------------------------------------
  // GENERAL key-value cache
  // ---------------------------------------------------------------------------

  /// Stores an arbitrary JSON-encodable value under [key].
  Future<void> put(String key, dynamic value) async {
    _ensureInitialized();
    await Hive.box<String>(_generalBoxName).put(key, jsonEncode(value));
  }

  /// Retrieves a cached value by [key].
  dynamic get(String key) {
    _ensureInitialized();
    final json = Hive.box<String>(_generalBoxName).get(key);
    return json != null ? jsonDecode(json) : null;
  }

  /// Removes a cached value.
  Future<void> remove(String key) async {
    _ensureInitialized();
    await Hive.box<String>(_generalBoxName).delete(key);
  }

  // ---------------------------------------------------------------------------
  // Cache management
  // ---------------------------------------------------------------------------

  /// Returns the total number of cached entries across all boxes.
  int get totalCachedItems {
    if (!_isInitialized) return 0;
    return Hive.box<String>(_workoutBoxName).length +
        Hive.box<String>(_exerciseBoxName).length +
        Hive.box<String>(_nutritionBoxName).length +
        Hive.box<String>(_foodBoxName).length +
        Hive.box<String>(_userBoxName).length +
        Hive.box<String>(_progressBoxName).length +
        Hive.box<String>(_sessionBoxName).length +
        Hive.box<String>(_generalBoxName).length;
  }

  /// Clears ALL caches (e.g. on logout).
  Future<void> clearAll() async {
    if (!_isInitialized) return;
    await Future.wait([
      Hive.box<String>(_workoutBoxName).clear(),
      Hive.box<String>(_exerciseBoxName).clear(),
      Hive.box<String>(_nutritionBoxName).clear(),
      Hive.box<String>(_foodBoxName).clear(),
      Hive.box<String>(_userBoxName).clear(),
      Hive.box<String>(_progressBoxName).clear(),
      Hive.box<String>(_sessionBoxName).clear(),
      Hive.box<String>(_generalBoxName).clear(),
    ]);
  }

  /// Close all Hive boxes.
  Future<void> close() async {
    if (!_isInitialized) return;
    await Hive.close();
    _isInitialized = false;
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});
