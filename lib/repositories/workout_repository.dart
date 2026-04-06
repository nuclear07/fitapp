import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/exercise_model.dart';
import '../models/workout_model.dart';
import '../services/supabase/database_service.dart';
import '../services/supabase/supabase_config.dart';
import '../services/local/hive_service.dart';
import '../services/mock/mock_data_service.dart';

/// Repository for workouts, exercises, sessions, search, filter, favorites
/// and history. In demo mode, data comes from [MockDataService].
class WorkoutRepository {
  final DatabaseService _databaseService;
  final HiveService _hiveService;
  final bool useMockData;

  // In-memory caches for demo mode.
  List<WorkoutModel>? _workoutsCache;
  List<WorkoutSession>? _sessionsCache;
  final Set<String> _favoriteIds = {};

  static const String _workoutCollection = 'workouts';
  static const String _exerciseCollection = 'exercises';
  static const String _sessionCollection = 'workout_sessions';
  static const String _favoriteCollection = 'favorites';

  WorkoutRepository({
    required DatabaseService databaseService,
    required HiveService hiveService,
    this.useMockData = true,
  })  : _databaseService = databaseService,
        _hiveService = hiveService {
      _workoutsCache = MockDataService.workouts;
      _sessionsCache = MockDataService.workoutSessions;
      _favoriteIds.addAll(MockDataService.favoriteWorkoutIds);
  }

  // ---------------------------------------------------------------------------
  // EXERCISES
  // ---------------------------------------------------------------------------

  /// Returns all available exercises.
  Future<List<ExerciseModel>> getAllExercises() async {
    // 1. Try local cache first.
    var cached = _hiveService.getCachedExercises();
    
    // 2. Inject default mockup exercises if missing
    if (cached.isEmpty) {
      final defaultExercises = MockDataService.exercises;
      await _hiveService.cacheExercises(
        defaultExercises.map((e) => {...e.toMap(), 'id': e.id}).toList()
      );
      cached = _hiveService.getCachedExercises();
    }

    final localExercises = cached.map((m) => ExerciseModel.fromMap(m, m['id'] ?? '')).toList();

    // 3. Attempt to fetch remote
    if (!useMockData) {
      try {
        final docs = await _databaseService.getCollection(collection: _exerciseCollection);
        if (docs.isNotEmpty) {
          final exercises = docs.map((e) => ExerciseModel.fromMap(e.value, e.key)).toList();
          await _hiveService.cacheExercises(
            exercises.map((e) => {...e.toMap(), 'id': e.id}).toList(),
          );
          return exercises;
        }
      } catch (e) {}
    }

    return localExercises;
  }

  /// Returns exercises filtered by [muscleGroup].
  Future<List<ExerciseModel>> getExercisesByMuscleGroup(String muscleGroup) async {
    final all = await getAllExercises();
    return all.where((e) => e.muscleGroup.toLowerCase() == muscleGroup.toLowerCase()).toList();
  }

  /// Returns exercises filtered by [difficulty].
  Future<List<ExerciseModel>> getExercisesByDifficulty(String difficulty) async {
    final all = await getAllExercises();
    return all.where((e) => e.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
  }

  /// Returns a single exercise by [id].
  Future<ExerciseModel?> getExerciseById(String id) async {
    final all = await getAllExercises();
    try {
      return all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // WORKOUTS
  // ---------------------------------------------------------------------------

  /// Returns all workouts (system + user-created).
  Future<List<WorkoutModel>> getAllWorkouts() async {
    // 1. Check local offline cache
    var cached = _hiveService.getCachedWorkouts();
    
    // 2. If cache is totally empty, inject default workouts
    if (cached.isEmpty) {
      final defaultWorkouts = MockDataService.workouts;
      for (final w in defaultWorkouts) {
        await _hiveService.cacheWorkout(w.id, {...w.toMap(), 'id': w.id});
      }
      cached = _hiveService.getCachedWorkouts(); // reload from hive
    }

    List<WorkoutModel> localWorkouts = cached.map((m) => WorkoutModel.fromMap(m, m['id'] ?? '')).toList();

    // 3. Attempt to fetch from Supabase (sync)
    if (!useMockData) {
      try {
        final docs = await _databaseService.getCollection(
          collection: _workoutCollection,
          orderBy: 'createdAt',
          descending: true,
        );
        if (docs.isNotEmpty) {
          final remoteWorkouts = docs.map((e) => WorkoutModel.fromMap(e.value, e.key)).toList();
          
          await _hiveService.cacheWorkouts(
            remoteWorkouts.map((w) => {...w.toMap(), 'id': w.id}).toList(),
          );
          return remoteWorkouts;
        }
      } catch (e) {
        // Silently fail if table doesn't exist or offline. Rely on local.
      }
    }

    return localWorkouts;
  }

  /// Returns a single workout by [id].
  Future<WorkoutModel?> getWorkoutById(String id) async {
    final all = await getAllWorkouts();
    try {
      return all.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Returns workouts filtered by [category].
  Future<List<WorkoutModel>> getWorkoutsByCategory(String category) async {
    final all = await getAllWorkouts();
    return all.where((w) => w.category.toLowerCase() == category.toLowerCase()).toList();
  }

  /// Returns workouts filtered by [difficulty].
  Future<List<WorkoutModel>> getWorkoutsByDifficulty(String difficulty) async {
    final all = await getAllWorkouts();
    return all.where((w) => w.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
  }

  /// Multi-criteria filter.
  Future<List<WorkoutModel>> filterWorkouts({
    String? category,
    String? difficulty,
    int? maxDurationMinutes,
    bool? isPremium,
  }) async {
    var results = await getAllWorkouts();
    if (category != null) {
      results = results.where((w) => w.category.toLowerCase() == category.toLowerCase()).toList();
    }
    if (difficulty != null) {
      results = results.where((w) => w.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
    }
    if (maxDurationMinutes != null) {
      results = results.where((w) => w.durationMinutes <= maxDurationMinutes).toList();
    }
    if (isPremium != null) {
      results = results.where((w) => w.isPremium == isPremium).toList();
    }
    return results;
  }

  // ---------------------------------------------------------------------------
  // SEARCH
  // ---------------------------------------------------------------------------

  /// Searches workouts by name or description (case-insensitive).
  Future<List<WorkoutModel>> searchWorkouts(String query) async {
    if (query.trim().isEmpty) return getAllWorkouts();
    final q = query.toLowerCase();
    final all = await getAllWorkouts();
    return all.where((w) =>
        w.name.toLowerCase().contains(q) ||
        w.description.toLowerCase().contains(q) ||
        w.category.toLowerCase().contains(q)).toList();
  }

  /// Searches exercises by name, description, or muscle group.
  Future<List<ExerciseModel>> searchExercises(String query) async {
    if (query.trim().isEmpty) return getAllExercises();
    final q = query.toLowerCase();
    final all = await getAllExercises();
    return all.where((e) =>
        e.name.toLowerCase().contains(q) ||
        e.description.toLowerCase().contains(q) ||
        e.muscleGroup.toLowerCase().contains(q)).toList();
  }

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  /// Creates a new custom workout. Returns the new workout ID.
  Future<String> createWorkout(WorkoutModel workout) async {
    final id = workout.id;
    
    // 1. Always apply to local offline storage first
    await _hiveService.cacheWorkout(id, {...workout.toMap(), 'id': id});
    
    // update memory cache if used
    _workoutsCache ??= [];
    _workoutsCache!.insert(0, workout);

    // 2. Sync to Supabase
    if (!useMockData) {
      try {
        await _databaseService.setDocument( // Upsert instead of insert
          collection: _workoutCollection,
          docId: id,
          data: workout.toMap(),
        );
      } catch (e) {
        // Offline or missing table
      }
    }
    
    return id;
  }

  /// Updates an existing workout.
  Future<void> updateWorkout(WorkoutModel workout) async {
    // 1. Local offline storage
    await _hiveService.cacheWorkout(workout.id, {...workout.toMap(), 'id': workout.id});
    
    _workoutsCache = (_workoutsCache ?? [])
        .map((w) => w.id == workout.id ? workout : w)
        .toList();

    // 2. Sync
    if (!useMockData) {
      try {
        await _databaseService.updateDocument(
          collection: _workoutCollection,
          docId: workout.id,
          data: workout.toMap(),
        );
      } catch (e) {}
    }
  }

  /// Deletes a workout by [id].
  Future<void> deleteWorkout(String id) async {
    // 1. Local offline delete
    await _hiveService.removeCachedWorkout(id);
    _workoutsCache?.removeWhere((w) => w.id == id);
    _favoriteIds.remove(id);

    // 2. Sync delete
    if (!useMockData) {
      try {
        await _databaseService.deleteDocument(collection: _workoutCollection, docId: id);
      } catch (e) {}
    }
  }

  // ---------------------------------------------------------------------------
  // FAVORITES
  // ---------------------------------------------------------------------------

  /// Returns whether a workout is favorited.
  bool isFavorite(String workoutId) => _favoriteIds.contains(workoutId);

  /// Returns all favorite workout IDs.
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  /// Returns favorite workouts.
  Future<List<WorkoutModel>> getFavoriteWorkouts() async {
    final all = await getAllWorkouts();
    return all.where((w) => _favoriteIds.contains(w.id)).toList();
  }

  /// Toggles the favorite status of a workout. Returns the new state.
  Future<bool> toggleFavorite(String workoutId, String userId) async {
    if (_favoriteIds.contains(workoutId)) {
      _favoriteIds.remove(workoutId);
    } else {
      _favoriteIds.add(workoutId);
    }

    // 1. Persist to Hive
    await _hiveService.put('favorites_$userId', _favoriteIds.toList());

    // 2. Sync remotely
    if (!useMockData) {
      try {
        if (!_favoriteIds.contains(workoutId)) {
          await _databaseService.deleteDocument(
            collection: _favoriteCollection,
            docId: '${userId}_$workoutId',
          );
        } else {
          await _databaseService.setDocument(
            collection: _favoriteCollection,
            docId: '${userId}_$workoutId',
            data: {'userId': userId, 'workoutId': workoutId, 'createdAt': DateTime.now().toIso8601String()},
          );
        }
      } catch (_) {}
    }

    return _favoriteIds.contains(workoutId);
  }

  /// Loads favorite IDs for a user.
  Future<void> loadFavorites(String userId) async {
    // 1. Try Hive first
    final cached = _hiveService.get('favorites_$userId');
    if (cached != null && cached is List) {
      _favoriteIds.clear();
      _favoriteIds.addAll(cached.cast<String>());
      return;
    }

    // 2. Fallback to mock or remote
    if (useMockData) {
      _favoriteIds.addAll(MockDataService.favoriteWorkoutIds);
      await _hiveService.put('favorites_$userId', _favoriteIds.toList());
      return;
    }

    try {
      final docs = await _databaseService.queryDocuments(
        collection: _favoriteCollection,
        field: 'userId',
        value: userId,
      );
      _favoriteIds.clear();
      _favoriteIds.addAll(docs.map((e) => e.value['workoutId'] as String));
      await _hiveService.put('favorites_$userId', _favoriteIds.toList());
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // WORKOUT SESSIONS (History)
  // ---------------------------------------------------------------------------

  /// Logs a completed workout session. Returns the session ID.
  Future<String> logWorkoutSession(WorkoutSession session) async {
    final id = session.id;

    // 1. Local Offline Save
    var cached = _hiveService.getCachedWorkoutSessions(session.userId);
    cached.removeWhere((s) => s['id'] == id);
    cached.insert(0, {...session.toMap(), 'id': id});
    await _hiveService.cacheWorkoutSessions(session.userId, cached);
    
    _sessionsCache ??= [];
    _sessionsCache!.insert(0, session);

    // 2. Sync
    if (!useMockData) {
      try {
        await _databaseService.setDocument(
          collection: _sessionCollection,
          docId: id,
          data: session.toMap(),
        );
      } catch (e) {
        // Fallback silently
      }
    }
    return id;
  }

  /// Returns all workout sessions for [userId], most recent first.
  Future<List<WorkoutSession>> getWorkoutHistory(String userId) async {
    // 1. Check local cache
    var cached = _hiveService.getCachedWorkoutSessions(userId);

    // Provide default session history so the UI is never blank for new users!
    if (cached.isEmpty) {
      final defaultSessions = MockDataService.workoutSessions.where((s) => s.userId == userId).toList();
      await _hiveService.cacheWorkoutSessions(
         userId,
         defaultSessions.map((s) => {...s.toMap(), 'id': s.id}).toList()
      );
      cached = _hiveService.getCachedWorkoutSessions(userId);
    }

    final localSessions = cached.map((m) => WorkoutSession.fromMap(m, m['id'] ?? '')).toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    // 2. Fetch remote (sync)
    if (!useMockData) {
      try {
        final docs = await _databaseService.queryDocuments(
          collection: _sessionCollection,
          field: 'userId',
          value: userId,
        );
        if (docs.isNotEmpty) {
           final remoteSessions = docs.map((e) => WorkoutSession.fromMap(e.value, e.key)).toList()
             ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
           
           // Cache all completely
           await _hiveService.cacheWorkoutSessions(
             userId, 
             remoteSessions.map((rs) => {...rs.toMap(), 'id': rs.id}).toList()
           );
           return remoteSessions;
        }
      } catch (e) {}
    }

    return localSessions;
  }

  /// Returns the number of sessions completed by [userId] in the last [days] days.
  Future<int> getSessionCountInPeriod(String userId, int days) async {
    final history = await getWorkoutHistory(userId);
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return history.where((s) => s.completedAt.isAfter(cutoff)).length;
  }

  /// Returns total calories burned across all sessions for [userId].
  Future<double> getTotalCaloriesBurned(String userId) async {
    final history = await getWorkoutHistory(userId);
    return history.fold<double>(0.0, (sum, s) => sum + s.caloriesBurned);
  }

  /// Returns the most recently completed session, or null.
  Future<WorkoutSession?> getLastSession(String userId) async {
    final history = await getWorkoutHistory(userId);
    return history.isNotEmpty ? history.first : null;
  }

  // ---------------------------------------------------------------------------
  // STATISTICS
  // ---------------------------------------------------------------------------

  /// Returns workout statistics for [userId].
  Future<Map<String, dynamic>> getWorkoutStats(String userId) async {
    final history = await getWorkoutHistory(userId);
    final now = DateTime.now();
    final thisWeek = history.where(
        (s) => s.completedAt.isAfter(now.subtract(const Duration(days: 7))));
    final thisMonth = history.where(
        (s) => s.completedAt.isAfter(now.subtract(const Duration(days: 30))));

    return {
      'totalSessions': history.length,
      'thisWeekSessions': thisWeek.length,
      'thisMonthSessions': thisMonth.length,
      'totalCalories': history.fold<double>(0.0, (s, e) => s + e.caloriesBurned),
      'thisWeekCalories': thisWeek.fold<double>(0.0, (s, e) => s + e.caloriesBurned),
      'totalDurationSeconds': history.fold<int>(0, (s, e) => s + e.durationSeconds),
      'averageDurationSeconds': history.isEmpty
          ? 0
          : history.fold<int>(0, (s, e) => s + e.durationSeconds) ~/ history.length,
    };
  }

  /// Returns distinct workout categories available.
  Future<List<String>> getCategories() async {
    final all = await getAllWorkouts();
    return all.map((w) => w.category).toSet().toList()..sort();
  }

  /// Returns distinct difficulty levels.
  List<String> get difficulties => ['Beginner', 'Intermediate', 'Advanced', 'Expert'];

  /// Returns distinct muscle groups.
  Future<List<String>> getMuscleGroups() async {
    final all = await getAllExercises();
    return all.map((e) => e.muscleGroup).toSet().toList()..sort();
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository(
    databaseService: ref.watch(databaseServiceProvider),
    hiveService: ref.watch(hiveServiceProvider),
    useMockData: SupabaseConfig.useMockData,
  );
});
