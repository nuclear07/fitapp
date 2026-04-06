import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/supabase/database_service.dart';
import '../services/supabase/supabase_config.dart';
import '../services/supabase/storage_service.dart';
import '../services/local/hive_service.dart';
import '../services/mock/mock_data_service.dart';

/// Repository for user profile CRUD operations.
/// In demo mode returns sample data from [MockDataService].
class UserRepository {
  final DatabaseService _databaseService;
  final StorageService _storageService;
  final HiveService _hiveService;
  final bool useMockData;

  // In-memory cache for demo mode.
  UserModel? _mockUser;

  static const String _collection = 'users';

  UserRepository({
    required DatabaseService databaseService,
    required StorageService storageService,
    required HiveService hiveService,
    this.useMockData = true,
  })  : _databaseService = databaseService,
        _storageService = storageService,
        _hiveService = hiveService {
    if (useMockData) {
      _mockUser = MockDataService.demoUser;
    }
  }

  // ===========================================================================
  // READ
  // ===========================================================================

  /// Returns the user profile for [userId].
  Future<UserModel?> getUserProfile(String userId, {bool forceRefresh = false}) async {
    // Always check Hive cache first for persistence across restarts
    if (!forceRefresh) {
      final cached = _hiveService.getCachedUserProfile(userId);
      if (cached != null) {
        final user = UserModel.fromMap(cached, userId);
        if (useMockData) {
          _mockUser = user; // Update in-memory cache
        }
        return user;
      }
    }
    
    if (useMockData) {
      final user = _mockUser ?? MockDataService.demoUser;
      // Cache for persistence
      await _hiveService.cacheUserProfile(userId, user.toMap());
      return user;
    }

    final doc = await _databaseService.getDocument(
      collection: _collection,
      docId: userId,
    );
    if (doc == null) return null;

    final user = UserModel.fromMap(doc, userId);
    await _hiveService.cacheUserProfile(userId, user.toMap());
    return user;
  }

  /// Returns a real-time stream of the user profile.
  Stream<UserModel?> userProfileStream(String userId) {
    if (useMockData) {
      return Stream.value(_mockUser ?? MockDataService.demoUser);
    }

    return _databaseService
        .documentStream(collection: _collection, docId: userId)
        .map((data) => data != null ? UserModel.fromMap(data, userId) : null);
  }

  // ===========================================================================
  // CREATE / UPDATE
  // ===========================================================================

  /// Creates a new user profile in Firestore.
  Future<void> createUserProfile(UserModel user) async {
    // Always cache to Hive for persistence
    await _hiveService.cacheUserProfile(user.id, user.toMap());
    
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockUser = user;
      return;
    }

    await _databaseService.setDocument(
      collection: _collection,
      docId: user.id,
      data: user.toMap(),
    );
  }

  /// Updates individual fields of the user profile.
  Future<UserModel> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    updates['updated_at'] = DateTime.now().toIso8601String();

    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final current = _mockUser ?? MockDataService.demoUser;
      _mockUser = UserModel.fromMap({...current.toMap(), ...updates}, userId);
      // Persist to Hive
      await _hiveService.cacheUserProfile(userId, _mockUser!.toMap());
      return _mockUser!;
    }

    await _databaseService.updateDocument(
      collection: _collection,
      docId: userId,
      data: updates,
    );

    final updated = await getUserProfile(userId, forceRefresh: true);
    if (updated != null) {
      await _hiveService.cacheUserProfile(userId, updated.toMap());
    }
    return updated!;
  }

  /// Convenience: update with a modified [UserModel].
  Future<UserModel> saveProfile(UserModel user) async {
    final updated = user.copyWith(updatedAt: DateTime.now());
    
    // Always persist to Hive
    await _hiveService.cacheUserProfile(user.id, updated.toMap());

    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockUser = updated;
      return updated;
    }

    await _databaseService.setDocument(
      collection: _collection,
      docId: user.id,
      data: updated.toMap(),
    );
    return updated;
  }

  // ===========================================================================
  // Profile Image
  // ===========================================================================

  /// Uploads a profile image and updates the user document. Returns the URL.
  Future<String> updateProfileImage(String userId, dynamic imageFile) async {
    if (useMockData) {
      // In mock mode, just simulate a delay and return a placeholder URL.
      await Future.delayed(const Duration(milliseconds: 300));
      const mockUrl = 'https://i.pravatar.cc/150?img=3';
      _mockUser = _mockUser?.copyWith(profileImage: mockUrl);
      return mockUrl;
    }

    final url = await _storageService.uploadProfileImage(
      userId: userId,
      file: imageFile as File,
    );

    await updateUserProfile(userId, {'profile_image': url});
    return url;
  }

  /// Removes the user's profile image.
  Future<void> removeProfileImage(String userId) async {
    await updateUserProfile(userId, {'profile_image': null});
  }

  // ===========================================================================
  // Fitness Details
  // ===========================================================================

  /// Updates the user's fitness goal.
  Future<void> updateFitnessGoal(String userId, String goal) =>
      updateUserProfile(userId, {'fitness_goal': goal}).then((_) {});

  /// Updates the user's activity level.
  Future<void> updateActivityLevel(String userId, String level) =>
      updateUserProfile(userId, {'activity_level': level}).then((_) {});

  /// Updates physical measurements.
  Future<void> updatePhysicalStats(
    String userId, {
    double? height,
    double? weight,
    int? age,
    String? gender,
  }) async {
    final updates = <String, dynamic>{};
    if (height != null) updates['height'] = height;
    if (weight != null) updates['weight'] = weight;
    if (age != null) updates['age'] = age;
    if (gender != null) updates['gender'] = gender;
    if (updates.isNotEmpty) {
      await updateUserProfile(userId, updates);
    }
  }

  // ===========================================================================
  // Streak & Achievements
  // ===========================================================================

  /// Increments the user's streak count.
  Future<int> incrementStreak(String userId) async {
    final user = await getUserProfile(userId);
    final newStreak = (user?.streakCount ?? 0) + 1;
    await updateUserProfile(userId, {'streak_count': newStreak});
    return newStreak;
  }

  /// Resets the streak to zero.
  Future<void> resetStreak(String userId) =>
      updateUserProfile(userId, {'streak_count': 0}).then((_) {});

  /// Adds an achievement ID to the user's list.
  Future<void> unlockAchievement(String userId, String achievementId) async {
    final user = await getUserProfile(userId);
    if (user == null) return;
    if (user.achievements.contains(achievementId)) return;

    final updated = [...user.achievements, achievementId];
    await updateUserProfile(userId, {'achievements': updated});
  }

  /// Toggles premium status.
  Future<void> setPremium(String userId, bool isPremium) =>
      updateUserProfile(userId, {'is_premium': isPremium}).then((_) {});

  // ===========================================================================
  // DELETE
  // ===========================================================================

  /// Deletes the user profile from Firestore and local cache.
  Future<void> deleteUserProfile(String userId) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockUser = null;
      return;
    }

    await _databaseService.deleteDocument(collection: _collection, docId: userId);
    await _hiveService.clearUserCache();

    // Also delete storage files.
    try {
      await _storageService.deleteFolder('users/$userId');
    } catch (_) {
      // Silently ignore if no files exist.
    }
  }

  // ===========================================================================
  // BMI Utility
  // ===========================================================================

  /// Calculates BMI from the user's stored height & weight.
  Future<double?> calculateBMI(String userId) async {
    final user = await getUserProfile(userId);
    if (user?.height == null || user?.weight == null) return null;
    final heightM = user!.height! / 100;
    return user.weight! / (heightM * heightM);
  }

  /// Returns a BMI category string.
  String bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  /// Available fitness goals for UI selection.
  List<String> get fitnessGoals => const [
        'Lose Weight',
        'Build Muscle',
        'Stay Fit',
        'Improve Endurance',
        'Flexibility',
        'General Wellness',
      ];

  /// Available activity levels for UI selection.
  List<String> get activityLevels => const [
        'Sedentary',
        'Light',
        'Moderate',
        'Active',
        'Very Active',
      ];
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    databaseService: ref.watch(databaseServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    hiveService: ref.watch(hiveServiceProvider),
    useMockData: SupabaseConfig.useMockData,
  );
});
