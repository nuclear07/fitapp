import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/progress_model.dart';
import '../services/supabase/database_service.dart';
import '../services/supabase/supabase_config.dart';
import '../services/local/hive_service.dart';
import '../services/mock/mock_data_service.dart';

/// Repository for weight tracking, body measurements, and fitness statistics.
/// In demo mode returns rich sample data from [MockDataService].
class ProgressRepository {
  final DatabaseService _databaseService;
  final HiveService _hiveService;
  final bool useMockData;

  // In-memory cache for demo mode.
  List<ProgressModel>? _cache;

  static const String _collection = 'progress';

  ProgressRepository({
    required DatabaseService databaseService,
    required HiveService hiveService,
    this.useMockData = true,
  })  : _databaseService = databaseService,
        _hiveService = hiveService {
    if (useMockData) {
      _cache = MockDataService.progressEntries;
    }
  }

  // ===========================================================================
  // CREATE
  // ===========================================================================

  /// Logs a new progress entry. Returns the entry ID.
  Future<String> addProgressEntry(ProgressModel entry) async {
    // Always persist to Hive for local storage
    final existing = _hiveService.getCachedProgressEntries(entry.userId);
    existing.add({...entry.toMap(), 'id': entry.id});
    await _hiveService.cacheProgressEntries(entry.userId, existing);
    
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      _cache ??= [];
      _cache!.add(entry);
      _cache!.sort((a, b) => b.date.compareTo(a.date));
      return entry.id;
    }

    final id = await _databaseService.addDocument(
      collection: _collection,
      data: entry.toMap(),
    );

    // Refresh cache.
    await _refreshCache(entry.userId);
    return id;
  }

  // ===========================================================================
  // READ
  // ===========================================================================

  /// Returns all progress entries for [userId], newest first.
  Future<List<ProgressModel>> getAllProgress(String userId) async {
    if (useMockData) {
      // Merge mock data with user-added entries from Hive
      final mockEntries = (_cache ?? MockDataService.progressEntries)
          .where((p) => p.userId == userId || p.userId == 'demo_user_001')
          .toList();
      
      // Get user-added entries from Hive
      final hiveCached = _hiveService.getCachedProgressEntries(userId);
      final hiveEntries = hiveCached
          .map((m) => ProgressModel.fromMap(m, m['id'] ?? ''))
          .toList();
      
      // Merge by ID (avoid duplicates)
      final merged = <String, ProgressModel>{};
      for (final e in mockEntries) {
        merged[e.id] = e;
      }
      for (final e in hiveEntries) {
        merged[e.id] = e; // User entries override mock
      }
      
      final result = merged.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return result;
    }

    final cached = _hiveService.getCachedProgressEntries(userId);

    try {
      final docs = await _databaseService.queryDocuments(
        collection: _collection,
        field: 'userId',
        value: userId,
        orderBy: 'date',
        descending: true,
      );
      final entries = docs.map((e) => ProgressModel.fromMap(e.value, e.key)).toList();

      await _hiveService.cacheProgressEntries(
        userId,
        entries.map((p) => {...p.toMap(), 'id': p.id}).toList(),
      );
      return entries;
    } catch (_) {
      if (cached.isNotEmpty) {
        return cached
            .map((m) => ProgressModel.fromMap(m, m['id'] ?? ''))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
      }
      return [];
    }
  }

  /// Returns progress entries for the last [days] days.
  Future<List<ProgressModel>> getProgressInRange(String userId, int days) async {
    final all = await getAllProgress(userId);
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return all.where((p) => p.date.isAfter(cutoff)).toList();
  }

  /// Returns the latest progress entry.
  Future<ProgressModel?> getLatestProgress(String userId) async {
    final all = await getAllProgress(userId);
    return all.isNotEmpty ? all.first : null;
  }

  /// Returns a single entry by [entryId].
  Future<ProgressModel?> getProgressById(String entryId) async {
    if (useMockData) {
      try {
        return (_cache ?? []).firstWhere((p) => p.id == entryId);
      } catch (_) {
        return null;
      }
    }

    final doc = await _databaseService.getDocument(
      collection: _collection,
      docId: entryId,
    );
    return doc != null ? ProgressModel.fromMap(doc, entryId) : null;
  }

  // ===========================================================================
  // UPDATE
  // ===========================================================================

  /// Updates an existing progress entry.
  Future<void> updateProgress(ProgressModel entry) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _cache = (_cache ?? [])
          .map((p) => p.id == entry.id ? entry : p)
          .toList();
      return;
    }

    await _databaseService.updateDocument(
      collection: _collection,
      docId: entry.id,
      data: entry.toMap(),
    );
    await _refreshCache(entry.userId);
  }

  // ===========================================================================
  // DELETE
  // ===========================================================================

  /// Deletes a progress entry.
  Future<void> deleteProgress(String entryId, String userId) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      _cache?.removeWhere((p) => p.id == entryId);
      return;
    }

    await _databaseService.deleteDocument(collection: _collection, docId: entryId);
    await _refreshCache(userId);
  }

  // ===========================================================================
  // WEIGHT TRACKING
  // ===========================================================================

  /// Returns weight entries as `[{date, weight}]` for charting.
  Future<List<Map<String, dynamic>>> getWeightHistory(String userId) async {
    final all = await getAllProgress(userId);
    return all
        .where((p) => p.weight != null)
        .map((p) => {'date': p.date, 'weight': p.weight})
        .toList()
      ..sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
  }

  /// Returns the current weight (latest entry).
  Future<double?> getCurrentWeight(String userId) async {
    final latest = await getLatestProgress(userId);
    return latest?.weight;
  }

  /// Returns the weight change over [days] days.
  Future<double?> getWeightChange(String userId, int days) async {
    final entries = await getProgressInRange(userId, days);
    final withWeight = entries.where((p) => p.weight != null).toList();
    if (withWeight.length < 2) return null;
    // newest ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ oldest
    return withWeight.first.weight! - withWeight.last.weight!;
  }

  // ===========================================================================
  // BODY FAT
  // ===========================================================================

  /// Returns body fat percentage history for charting.
  Future<List<Map<String, dynamic>>> getBodyFatHistory(String userId) async {
    final all = await getAllProgress(userId);
    return all
        .where((p) => p.bodyFatPercentage != null)
        .map((p) => {'date': p.date, 'bodyFat': p.bodyFatPercentage})
        .toList()
      ..sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
  }

  // ===========================================================================
  // MEASUREMENTS
  // ===========================================================================

  /// Returns the latest body measurements.
  Future<Map<String, double>?> getLatestMeasurements(String userId) async {
    final latest = await getLatestProgress(userId);
    return latest?.measurements;
  }

  /// Returns measurement history for a specific bodypart [key] (e.g. "waist").
  Future<List<Map<String, dynamic>>> getMeasurementHistory(
      String userId, String key) async {
    final all = await getAllProgress(userId);
    return all
        .where((p) => p.measurements != null && p.measurements!.containsKey(key))
        .map((p) => {'date': p.date, 'value': p.measurements![key]})
        .toList()
      ..sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
  }

  // ===========================================================================
  // STATISTICS
  // ===========================================================================

  /// Returns a comprehensive stats summary for [userId].
  Future<Map<String, dynamic>> getStats(String userId) async {
    final all = await getAllProgress(userId);
    if (all.isEmpty) {
      return {
        'totalEntries': 0,
        'currentWeight': null,
        'startWeight': null,
        'weightChange': null,
        'currentBodyFat': null,
        'totalCaloriesBurned': 0.0,
        'totalWorkoutsCompleted': 0,
        'averageSteps': 0,
        'averageWater': 0.0,
      };
    }

    final oldest = all.last;
    final newest = all.first;
    final totalCal = all.fold(0.0, (s, p) => s + (p.caloriesBurned ?? 0));
    final totalWorkouts = all.fold(0, (s, p) => s + (p.workoutsCompleted ?? 0));
    final stepsEntries = all.where((p) => p.stepsCount != null);
    final waterEntries = all.where((p) => p.waterIntakeMl != null);

    return {
      'totalEntries': all.length,
      'currentWeight': newest.weight,
      'startWeight': oldest.weight,
      'weightChange': (newest.weight != null && oldest.weight != null)
          ? newest.weight! - oldest.weight!
          : null,
      'currentBodyFat': newest.bodyFatPercentage,
      'totalCaloriesBurned': totalCal,
      'totalWorkoutsCompleted': totalWorkouts,
      'averageSteps': stepsEntries.isNotEmpty
          ? stepsEntries.fold(0, (s, p) => s + p.stepsCount!) ~/ stepsEntries.length
          : 0,
      'averageWater': waterEntries.isNotEmpty
          ? waterEntries.fold(0.0, (s, p) => s + p.waterIntakeMl!) / waterEntries.length
          : 0.0,
    };
  }

  /// Returns weekly averages for the last [weeks] weeks.
  Future<List<Map<String, dynamic>>> getWeeklyAverages(String userId, int weeks) async {
    final all = await getAllProgress(userId);
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];

    for (int w = 0; w < weeks; w++) {
      final weekStart = now.subtract(Duration(days: (w + 1) * 7));
      final weekEnd = now.subtract(Duration(days: w * 7));
      final entries = all.where(
          (p) => p.date.isAfter(weekStart) && p.date.isBefore(weekEnd));

      if (entries.isEmpty) {
        result.add({'weekStart': weekStart, 'avgWeight': null, 'avgCalories': null});
        continue;
      }

      final wEntries = entries.where((p) => p.weight != null);
      final cEntries = entries.where((p) => p.caloriesBurned != null);

      result.add({
        'weekStart': weekStart,
        'avgWeight': wEntries.isNotEmpty
            ? wEntries.fold(0.0, (s, p) => s + p.weight!) / wEntries.length
            : null,
        'avgCalories': cEntries.isNotEmpty
            ? cEntries.fold(0.0, (s, p) => s + p.caloriesBurned!) / cEntries.length
            : null,
      });
    }
    return result.reversed.toList();
  }

  // ===========================================================================
  // Helpers
  // ===========================================================================

  Future<void> _refreshCache(String userId) async {
    final docs = await _databaseService.queryDocuments(
      collection: _collection,
      field: 'userId',
      value: userId,
      orderBy: 'date',
      descending: true,
    );
    final entries = docs.map((e) => ProgressModel.fromMap(e.value, e.key)).toList();
    await _hiveService.cacheProgressEntries(
      userId,
      entries.map((p) => {...p.toMap(), 'id': p.id}).toList(),
    );
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(
    databaseService: ref.watch(databaseServiceProvider),
    hiveService: ref.watch(hiveServiceProvider),
    useMockData: SupabaseConfig.useMockData,
  );
});
