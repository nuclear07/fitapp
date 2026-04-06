import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/repositories/workout_repository.dart';
import 'package:fitpro/providers/auth_provider.dart';

// =============================================================================
// WORKOUT LIST
// =============================================================================

class WorkoutListState {
  final List<WorkoutModel> workouts;
  final List<WorkoutModel> filtered;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String? categoryFilter;
  final String? difficultyFilter;

  const WorkoutListState({
    this.workouts = const [],
    this.filtered = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.categoryFilter,
    this.difficultyFilter,
  });

  WorkoutListState copyWith({
    List<WorkoutModel>? workouts,
    List<WorkoutModel>? filtered,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? categoryFilter,
    String? difficultyFilter,
    bool clearError = false,
    bool clearCategory = false,
    bool clearDifficulty = false,
  }) {
    return WorkoutListState(
      workouts: workouts ?? this.workouts,
      filtered: filtered ?? this.filtered,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: clearCategory ? null : (categoryFilter ?? this.categoryFilter),
      difficultyFilter: clearDifficulty ? null : (difficultyFilter ?? this.difficultyFilter),
    );
  }
}

class WorkoutListNotifier extends StateNotifier<WorkoutListState> {
  final WorkoutRepository _repo;

  WorkoutListNotifier(this._repo) : super(const WorkoutListState());

  /// Loads all workouts from the repository.
  Future<void> loadWorkouts() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final workouts = await _repo.getAllWorkouts();
      state = state.copyWith(
        workouts: workouts,
        filtered: workouts,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Creates a new custom workout.
  Future<void> createWorkout(WorkoutModel workout) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.createWorkout(workout);
      await loadWorkouts();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Updates an existing workout.
  Future<void> updateWorkout(WorkoutModel workout) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.updateWorkout(workout);
      await loadWorkouts();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Deletes a workout by ID.
  Future<void> deleteWorkout(String workoutId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.deleteWorkout(workoutId);
      await loadWorkouts();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Searches workouts by query string.
  Future<void> search(String query) async {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  /// Sets the category filter.
  void setCategoryFilter(String? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(categoryFilter: category);
    }
    _applyFilters();
  }

  /// Sets the difficulty filter.
  void setDifficultyFilter(String? difficulty) {
    if (difficulty == null) {
      state = state.copyWith(clearDifficulty: true);
    } else {
      state = state.copyWith(difficultyFilter: difficulty);
    }
    _applyFilters();
  }

  /// Clears all filters and search.
  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearCategory: true,
      clearDifficulty: true,
      filtered: state.workouts,
    );
  }

  void _applyFilters() {
    var results = List<WorkoutModel>.from(state.workouts);

    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      results = results.where((w) =>
          w.name.toLowerCase().contains(q) ||
          w.description.toLowerCase().contains(q) ||
          w.category.toLowerCase().contains(q)).toList();
    }

    if (state.categoryFilter != null) {
      results = results
          .where((w) => w.category.toLowerCase() == state.categoryFilter!.toLowerCase())
          .toList();
    }

    if (state.difficultyFilter != null) {
      results = results
          .where((w) => w.difficulty.toLowerCase() == state.difficultyFilter!.toLowerCase())
          .toList();
    }

    state = state.copyWith(filtered: results);
  }
}

final workoutListProvider =
    StateNotifierProvider<WorkoutListNotifier, WorkoutListState>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return WorkoutListNotifier(repo);
});

// =============================================================================
// WORKOUT SESSION (Active)
// =============================================================================

class WorkoutSessionState {
  final WorkoutModel? workout;
  final int currentExerciseIndex;
  final int elapsedSeconds;
  final bool isRunning;
  final bool isPaused;
  final bool isCompleted;
  final List<String> completedExerciseIds;
  final double caloriesBurned;

  const WorkoutSessionState({
    this.workout,
    this.currentExerciseIndex = 0,
    this.elapsedSeconds = 0,
    this.isRunning = false,
    this.isPaused = false,
    this.isCompleted = false,
    this.completedExerciseIds = const [],
    this.caloriesBurned = 0,
  });

  WorkoutSessionState copyWith({
    WorkoutModel? workout,
    int? currentExerciseIndex,
    int? elapsedSeconds,
    bool? isRunning,
    bool? isPaused,
    bool? isCompleted,
    List<String>? completedExerciseIds,
    double? caloriesBurned,
    bool clearWorkout = false,
  }) {
    return WorkoutSessionState(
      workout: clearWorkout ? null : (workout ?? this.workout),
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      isCompleted: isCompleted ?? this.isCompleted,
      completedExerciseIds: completedExerciseIds ?? this.completedExerciseIds,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
    );
  }
}

class WorkoutSessionNotifier extends StateNotifier<WorkoutSessionState> {
  final WorkoutRepository _repo;
  final Ref _ref;
  Timer? _timer;

  WorkoutSessionNotifier(this._repo, this._ref)
      : super(const WorkoutSessionState());

  /// Starts a new workout session.
  void startWorkout(WorkoutModel workout) {
    _timer?.cancel();
    state = WorkoutSessionState(
      workout: workout,
      isRunning: true,
    );
    _startTimer();
  }

  /// Pauses the current session.
  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false, isPaused: true);
  }

  /// Resumes a paused session.
  void resume() {
    state = state.copyWith(isRunning: true, isPaused: false);
    _startTimer();
  }

  /// Moves to the next exercise in the workout.
  void nextExercise() {
    final workout = state.workout;
    if (workout == null) return;

    final currentExercise = workout.exercises[state.currentExerciseIndex];
    final completedIds = [...state.completedExerciseIds, currentExercise.id];
    final calories = state.caloriesBurned + currentExercise.calories;

    final nextIndex = state.currentExerciseIndex + 1;
    if (nextIndex >= workout.exercises.length) {
      // Workout complete.
      _completeWorkout(completedIds, calories);
    } else {
      state = state.copyWith(
        currentExerciseIndex: nextIndex,
        completedExerciseIds: completedIds,
        caloriesBurned: calories,
      );
    }
  }

  /// Moves to the previous exercise (e.g. user taps back).
  void previousExercise() {
    if (state.currentExerciseIndex > 0) {
      state = state.copyWith(
        currentExerciseIndex: state.currentExerciseIndex - 1,
      );
    }
  }

  /// Skips the current exercise without marking it complete.
  void skipExercise() {
    final workout = state.workout;
    if (workout == null) return;

    final nextIndex = state.currentExerciseIndex + 1;
    if (nextIndex >= workout.exercises.length) {
      _completeWorkout(state.completedExerciseIds, state.caloriesBurned);
    } else {
      state = state.copyWith(currentExerciseIndex: nextIndex);
    }
  }

  /// Finishes the workout immediately.
  Future<void> finishWorkout() async {
    final workout = state.workout;
    if (workout == null) return;

    // Mark remaining exercise as complete.
    final currentExercise = workout.exercises[state.currentExerciseIndex];
    final completedIds = [...state.completedExerciseIds, currentExercise.id];
    final calories = state.caloriesBurned + currentExercise.calories;

    await _completeWorkout(completedIds, calories);
  }

  Future<void> _completeWorkout(
    List<String> completedIds,
    double calories,
  ) async {
    _timer?.cancel();
    state = state.copyWith(
      isRunning: false,
      isPaused: false,
      isCompleted: true,
      completedExerciseIds: completedIds,
      caloriesBurned: calories,
    );

    // Log the session.
    final authState = _ref.read(authProvider);
    final userId = authState.user?.id ?? 'demo_user_001';
    final now = DateTime.now();

    final session = WorkoutSession(
      id: 'session_${now.millisecondsSinceEpoch}',
      workoutId: state.workout!.id,
      workoutName: state.workout!.name,
      userId: userId,
      startedAt: now.subtract(Duration(seconds: state.elapsedSeconds)),
      completedAt: now,
      durationSeconds: state.elapsedSeconds,
      caloriesBurned: calories,
      completedExerciseIds: completedIds,
    );

    await _repo.logWorkoutSession(session);
  }

  /// Cancels and resets the session.
  void cancelWorkout() {
    _timer?.cancel();
    state = const WorkoutSessionState();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isRunning) {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final workoutSessionProvider =
    StateNotifierProvider<WorkoutSessionNotifier, WorkoutSessionState>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return WorkoutSessionNotifier(repo, ref);
});

// =============================================================================
// WORKOUT FAVORITES
// =============================================================================

class WorkoutFavoritesState {
  final Set<String> favoriteIds;
  final List<WorkoutModel> favorites;
  final bool isLoading;

  const WorkoutFavoritesState({
    this.favoriteIds = const {},
    this.favorites = const [],
    this.isLoading = false,
  });

  WorkoutFavoritesState copyWith({
    Set<String>? favoriteIds,
    List<WorkoutModel>? favorites,
    bool? isLoading,
  }) {
    return WorkoutFavoritesState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WorkoutFavoritesNotifier extends StateNotifier<WorkoutFavoritesState> {
  final WorkoutRepository _repo;
  final Ref _ref;

  WorkoutFavoritesNotifier(this._repo, this._ref)
      : super(const WorkoutFavoritesState());

  /// Loads favorite workouts for the current user.
  Future<void> loadFavorites() async {
    state = state.copyWith(isLoading: true);
    try {
      final authState = _ref.read(authProvider);
      final userId = authState.user?.id ?? 'demo_user_001';

      await _repo.loadFavorites(userId);
      final favorites = await _repo.getFavoriteWorkouts();
      state = state.copyWith(
        favoriteIds: _repo.favoriteIds,
        favorites: favorites,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Toggles the favorite status of a workout.
  Future<void> toggleFavorite(String workoutId) async {
    final authState = _ref.read(authProvider);
    final userId = authState.user?.id ?? 'demo_user_001';

    await _repo.toggleFavorite(workoutId, userId);
    final favorites = await _repo.getFavoriteWorkouts();
    state = state.copyWith(
      favoriteIds: _repo.favoriteIds,
      favorites: favorites,
    );
  }

  /// Returns whether a specific workout is a favorite.
  bool isFavorite(String workoutId) => state.favoriteIds.contains(workoutId);
}

final workoutFavoritesProvider =
    StateNotifierProvider<WorkoutFavoritesNotifier, WorkoutFavoritesState>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return WorkoutFavoritesNotifier(repo, ref);
});

// =============================================================================
// WORKOUT HISTORY
// =============================================================================

class WorkoutHistoryState {
  final List<WorkoutSession> sessions;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic> stats;

  const WorkoutHistoryState({
    this.sessions = const [],
    this.isLoading = false,
    this.error,
    this.stats = const {},
  });

  WorkoutHistoryState copyWith({
    List<WorkoutSession>? sessions,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? stats,
    bool clearError = false,
  }) {
    return WorkoutHistoryState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      stats: stats ?? this.stats,
    );
  }
}

class WorkoutHistoryNotifier extends StateNotifier<WorkoutHistoryState> {
  final WorkoutRepository _repo;
  final Ref _ref;

  WorkoutHistoryNotifier(this._repo, this._ref)
      : super(const WorkoutHistoryState());

  /// Loads the workout history for the current user.
  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authState = _ref.read(authProvider);
      final userId = authState.user?.id ?? 'demo_user_001';

      final sessions = await _repo.getWorkoutHistory(userId);
      final stats = await _repo.getWorkoutStats(userId);

      state = state.copyWith(
        sessions: sessions,
        stats: stats,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Gets the total session count for the last [days] days.
  Future<int> getSessionCount(int days) async {
    final authState = _ref.read(authProvider);
    final userId = authState.user?.id ?? 'demo_user_001';
    return _repo.getSessionCountInPeriod(userId, days);
  }
}

final workoutHistoryProvider =
    StateNotifierProvider<WorkoutHistoryNotifier, WorkoutHistoryState>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return WorkoutHistoryNotifier(repo, ref);
});
