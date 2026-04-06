import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/models/user_model.dart';
import 'package:fitpro/repositories/user_repository.dart';
import 'package:fitpro/providers/auth_provider.dart';

// ---------------------------------------------------------------------------
// User Profile State
// ---------------------------------------------------------------------------

class UserProfileState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final double? bmi;
  final String? bmiCategory;

  const UserProfileState({
    this.user,
    this.isLoading = false,
    this.error,
    this.bmi,
    this.bmiCategory,
  });

  UserProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    double? bmi,
    String? bmiCategory,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return UserProfileState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      bmi: bmi ?? this.bmi,
      bmiCategory: bmiCategory ?? this.bmiCategory,
    );
  }

  static const initial = UserProfileState();
}

// ---------------------------------------------------------------------------
// User Profile Notifier
// ---------------------------------------------------------------------------

class UserProfileNotifier extends StateNotifier<UserProfileState> {
  final UserRepository _userRepo;
  final Ref _ref;

  UserProfileNotifier(this._userRepo, this._ref)
      : super(UserProfileState.initial);

  /// Loads the user profile for the currently authenticated user.
  Future<void> loadProfile() async {
    final authState = _ref.read(authProvider);
    final userId = authState.user?.id;
    if (userId == null || userId.isEmpty) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _userRepo.getUserProfile(userId);
      double? bmi;
      String? bmiCat;
      if (user != null) {
        bmi = await _userRepo.calculateBMI(userId);
        if (bmi != null) {
          bmiCat = _userRepo.bmiCategory(bmi);
        }
      }
      state = state.copyWith(
        user: user,
        isLoading: false,
        bmi: bmi,
        bmiCategory: bmiCat,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Updates the user profile with the given [updates] map.
  Future<void> updateProfile(Map<String, dynamic> updates) async {
    final userId = state.user?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _userRepo.updateUserProfile(userId, updates);
      final bmi = await _userRepo.calculateBMI(userId);
      final bmiCat = bmi != null ? _userRepo.bmiCategory(bmi) : null;

      state = state.copyWith(
        user: updated,
        isLoading: false,
        bmi: bmi,
        bmiCategory: bmiCat,
      );

      // Sync with auth state.
      _ref.read(authProvider.notifier).setUser(updated);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Uploads and updates the user's profile image.
  Future<void> uploadProfilePhoto(dynamic imageFile) async {
    final userId = state.user?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _userRepo.updateProfileImage(userId, imageFile);
      final updated = await _userRepo.getUserProfile(userId);
      
      state = state.copyWith(
        user: updated,
        isLoading: false,
      );

      if (updated != null) {
        _ref.read(authProvider.notifier).setUser(updated);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Updates the user's weight and recalculates BMI.
  Future<void> updateWeight(double weight) async {
    final userId = state.user?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _userRepo.updatePhysicalStats(userId, weight: weight);
      final updated = await _userRepo.getUserProfile(userId);
      final bmi = await _userRepo.calculateBMI(userId);
      final bmiCat = bmi != null ? _userRepo.bmiCategory(bmi) : null;

      state = state.copyWith(
        user: updated,
        isLoading: false,
        bmi: bmi,
        bmiCategory: bmiCat,
      );

      if (updated != null) {
        _ref.read(authProvider.notifier).setUser(updated);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Updates fitness goal and activity level.
  Future<void> updateGoals({
    String? fitnessGoal,
    String? activityLevel,
  }) async {
    final userId = state.user?.id;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updates = <String, dynamic>{};
      if (fitnessGoal != null) updates['fitness_goal'] = fitnessGoal;
      if (activityLevel != null) updates['activity_level'] = activityLevel;

      if (updates.isNotEmpty) {
        final updated = await _userRepo.updateUserProfile(userId, updates);
        state = state.copyWith(user: updated, isLoading: false);
        _ref.read(authProvider.notifier).setUser(updated);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Calculates BMI from the current user's height and weight.
  Future<void> calculateBMI() async {
    final userId = state.user?.id;
    if (userId == null) return;

    try {
      final bmi = await _userRepo.calculateBMI(userId);
      final bmiCat = bmi != null ? _userRepo.bmiCategory(bmi) : null;
      state = state.copyWith(bmi: bmi, bmiCategory: bmiCat);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileState>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UserProfileNotifier(userRepo, ref);
});
