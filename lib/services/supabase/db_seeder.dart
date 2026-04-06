import 'package:flutter/foundation.dart';
import 'package:fitpro/services/supabase/database_service.dart';
import 'package:fitpro/services/mock/mock_data_service.dart';

/// Unobtrusively seeds Supabase tables if they are empty, preventing
/// the UI from rendering perfectly blank states directly transitioning
/// from mock data.
class DatabaseSeeder {
  static Future<void> seedIfNeeded() async {
    try {
      // Connect to Live Supabase
      final db = DatabaseService(useMockData: false);

      debugPrint('Checking databases for missing seed data...');

      // 1. Exercises
      final exCount = await db.countDocuments(collection: 'exercises');
      if (exCount == 0) {
        debugPrint('Seeding exercises...');
        await db.batchSet(
          collection: 'exercises',
          documents: MockDataService.exerciseSeedData,
        );
      }

      // 2. Predefined Workouts
      final wkCount = await db.countDocuments(collection: 'workouts');
      if (wkCount == 0) {
        debugPrint('Seeding predefined workouts...');
        await db.batchSet(
          collection: 'workouts',
          documents: MockDataService.workoutSeedData,
        );
      }

      // 3. Food Items
      final foodCount = await db.countDocuments(collection: 'food_items');
      if (foodCount == 0) {
        debugPrint('Seeding food items...');
        await db.batchSet(
          collection: 'food_items',
          documents: MockDataService.foodSeedData,
        );
      }

      debugPrint('Database seeding verification complete.');
    } catch (e) {
      debugPrint('Error during Database Seeding: $e');
    }
  }
}
