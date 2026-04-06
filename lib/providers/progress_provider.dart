import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/models/achievement_model.dart';
import 'package:fitpro/models/progress_model.dart';
import 'package:fitpro/repositories/progress_repository.dart';
import 'package:fitpro/repositories/user_repository.dart';
import 'package:fitpro/providers/auth_provider.dart';

// =============================================================================
// PROGRESS
// =============================================================================

class ProgressState {
  final List<ProgressModel> entries;
  final List<Map<String, dynamic>> weightHistory;
  final List<Map<String, dynamic>> bodyFatHistory;
  final Map<String, double>? latestMeasurements;
  final Map<String, dynamic> stats;
  final double? currentWeight;
  final double? weightChange;
  final bool isLoading;
  final String? error;

  const ProgressState({
    this.entries = const [],
    this.weightHistory = const [],
    this.bodyFatHistory = const [],
    this.latestMeasurements,
    this.stats = const {},
    this.currentWeight,
    this.weightChange,
    this.isLoading = false,
    this.error,
  });

  ProgressState copyWith({
    List<ProgressModel>? entries,
    List<Map<String, dynamic>>? weightHistory,
    List<Map<String, dynamic>>? bodyFatHistory,
    Map<String, double>? latestMeasurements,
    Map<String, dynamic>? stats,
    double? currentWeight,
    double? weightChange,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearMeasurements = false,
  }) {
    return ProgressState(
      entries: entries ?? this.entries,
      weightHistory: weightHistory ?? this.weightHistory,
      bodyFatHistory: bodyFatHistory ?? this.bodyFatHistory,
      latestMeasurements:
          clearMeasurements ? null : (latestMeasurements ?? this.latestMeasurements),
      stats: stats ?? this.stats,
      currentWeight: currentWeight ?? this.currentWeight,
      weightChange: weightChange ?? this.weightChange,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ProgressNotifier extends StateNotifier<ProgressState> {
  final ProgressRepository _progressRepo;
  final Ref _ref;

  ProgressNotifier(this._progressRepo, this._ref)
      : super(const ProgressState());

  String get _userId {
    final authState = _ref.read(authProvider);
    return authState.user?.id ?? 'demo_user_001';
  }

  /// Loads all progress data for the current user.
  Future<void> loadProgress() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final entries = await _progressRepo.getAllProgress(_userId);
      final weightHistory = await _progressRepo.getWeightHistory(_userId);
      final bodyFatHistory = await _progressRepo.getBodyFatHistory(_userId);
      final measurements = await _progressRepo.getLatestMeasurements(_userId);
      final stats = await _progressRepo.getStats(_userId);
      final currentWeight = await _progressRepo.getCurrentWeight(_userId);
      final weightChange = await _progressRepo.getWeightChange(_userId, 30);

      state = state.copyWith(
        entries: entries,
        weightHistory: weightHistory,
        bodyFatHistory: bodyFatHistory,
        latestMeasurements: measurements,
        stats: stats,
        currentWeight: currentWeight,
        weightChange: weightChange,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Adds a new progress entry.
  Future<void> addEntry(ProgressModel entry) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _progressRepo.addProgressEntry(entry);
      await loadProgress();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Updates an existing progress entry.
  Future<void> updateEntry(ProgressModel entry) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _progressRepo.updateProgress(entry);
      await loadProgress();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Deletes a progress entry.
  Future<void> deleteEntry(String entryId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _progressRepo.deleteProgress(entryId, _userId);
      await loadProgress();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Returns progress entries for the given number of days.
  Future<List<ProgressModel>> getProgressInRange(int days) async {
    return _progressRepo.getProgressInRange(_userId, days);
  }

  /// Returns weekly averages for charting.
  Future<List<Map<String, dynamic>>> getWeeklyAverages(int weeks) async {
    return _progressRepo.getWeeklyAverages(_userId, weeks);
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>((ref) {
  final progressRepo = ref.watch(progressRepositoryProvider);
  return ProgressNotifier(progressRepo, ref);
});

// =============================================================================
// ACHIEVEMENTS
// =============================================================================

class AchievementState {
  final List<AchievementModel> all;
  final List<AchievementModel> unlocked;
  final List<AchievementModel> locked;
  final bool isLoading;
  final String? error;

  const AchievementState({
    this.all = const [],
    this.unlocked = const [],
    this.locked = const [],
    this.isLoading = false,
    this.error,
  });

  double get progress =>
      all.isEmpty ? 0.0 : unlocked.length / all.length;

  AchievementState copyWith({
    List<AchievementModel>? all,
    List<AchievementModel>? unlocked,
    List<AchievementModel>? locked,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AchievementState(
      all: all ?? this.all,
      unlocked: unlocked ?? this.unlocked,
      locked: locked ?? this.locked,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AchievementNotifier extends StateNotifier<AchievementState> {
  final UserRepository _userRepo;
  final Ref _ref;

  AchievementNotifier(this._userRepo, this._ref)
      : super(const AchievementState());

  /// Loads achievements for the current user, comparing against defaults.
  Future<void> loadAchievements() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authState = _ref.read(authProvider);
      final userId = authState.user?.id ?? 'demo_user_001';
      final user = await _userRepo.getUserProfile(userId);

      final unlockedIds = user?.achievements ?? [];
      final defaults = AchievementModel.defaultAchievements;

      final all = defaults.map((a) {
        final isUnlocked = unlockedIds.contains(a.id);
        return AchievementModel(
          id: a.id,
          title: a.title,
          description: a.description,
          iconName: a.iconName,
          category: a.category,
          requirement: a.requirement,
          isUnlocked: isUnlocked,
          unlockedAt: isUnlocked ? DateTime.now() : null,
        );
      }).toList();

      state = state.copyWith(
        all: all,
        unlocked: all.where((a) => a.isUnlocked).toList(),
        locked: all.where((a) => !a.isUnlocked).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Unlocks an achievement by its ID.
  Future<void> unlock(String achievementId) async {
    try {
      final authState = _ref.read(authProvider);
      final userId = authState.user?.id ?? 'demo_user_001';

      await _userRepo.unlockAchievement(userId, achievementId);
      await loadAchievements();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Checks whether an achievement is unlocked.
  bool isUnlocked(String achievementId) =>
      state.unlocked.any((a) => a.id == achievementId);
}

final achievementProvider =
    StateNotifierProvider<AchievementNotifier, AchievementState>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return AchievementNotifier(userRepo, ref);
});
