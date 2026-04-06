import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/food_model.dart';
import '../models/meal_model.dart';
import '../services/supabase/database_service.dart';
import '../services/supabase/supabase_config.dart';
import '../services/local/hive_service.dart';
import '../services/local/preferences_service.dart';
import '../services/mock/mock_data_service.dart';

/// Repository for nutrition tracking: meals, food search, and water intake.
/// In demo mode all data comes from [MockDataService].
class NutritionRepository {
  final DatabaseService _databaseService;
  final HiveService _hiveService;
  final PreferencesService _prefsService;
  final bool useMockData;

  // In-memory caches for demo mode.
  List<FoodModel>? _foodCache;
  final Map<String, List<MealModel>> _mealsCache = {}; // dateKey -> meals
  final Map<String, double> _waterCache = {}; // dateKey -> ml

  static const String _mealCollection = 'meals';
  static const String _foodCollection = 'foods';
  static const String _waterCollection = 'water_log';

  NutritionRepository({
    required DatabaseService databaseService,
    required HiveService hiveService,
    required PreferencesService prefsService,
    this.useMockData = true,
  })  : _databaseService = databaseService,
        _hiveService = hiveService,
        _prefsService = prefsService {
    if (useMockData) {
      _foodCache = MockDataService.foodItems;
      final todayKey = _dateKey(DateTime.now());
      final yesterdayKey = _dateKey(DateTime.now().subtract(const Duration(days: 1)));
      _mealsCache[todayKey] = MockDataService.todayMeals;
      _mealsCache[yesterdayKey] = MockDataService.yesterdayMeals;
      _waterCache[todayKey] = MockDataService.todayWaterIntakeMl;
      _waterCache[yesterdayKey] = 2250.0;
    }
  }

  /// Formats a date to `yyyy-MM-dd` for cache keys.
  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  // ===========================================================================
  // FOOD ITEMS
  // ===========================================================================

  /// Returns all available food items.
  Future<List<FoodModel>> getAllFoodItems() async {
    if (useMockData) {
      return _foodCache ?? MockDataService.foodItems;
    }

    final cached = _hiveService.getCachedFoodItems();
    if (cached.isNotEmpty) {
      return cached.map((m) => FoodModel.fromMap(m, m['id'] ?? '')).toList();
    }

    final docs = await _databaseService.getCollection(collection: _foodCollection);
    final items = docs.map((e) => FoodModel.fromMap(e.value, e.key)).toList();

    await _hiveService.cacheFoodItems(
      items.map((f) => {...f.toMap(), 'id': f.id}).toList(),
    );
    return items;
  }

  /// Returns a single food item by [id].
  Future<FoodModel?> getFoodItemById(String id) async {
    final all = await getAllFoodItems();
    try {
      return all.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Searches food by name (case-insensitive).
  Future<List<FoodModel>> searchFood(String query) async {
    if (query.trim().isEmpty) return getAllFoodItems();
    final q = query.toLowerCase();
    final all = await getAllFoodItems();
    return all.where((f) => f.name.toLowerCase().contains(q)).toList();
  }

  /// Searches food by barcode.
  Future<FoodModel?> searchByBarcode(String barcode) async {
    final all = await getAllFoodItems();
    try {
      return all.firstWhere((f) => f.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  /// Adds a custom food item. Returns the new food ID.
  Future<String> addCustomFood(FoodModel food) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _foodCache ??= [];
      _foodCache!.add(food);
      return food.id;
    }

    return _databaseService.addDocument(
      collection: _foodCollection,
      data: food.toMap(),
    );
  }

  // ===========================================================================
  // MEALS (Daily Logging)
  // ===========================================================================

  Future<String> logMeal(MealModel meal) async {
    final key = _dateKey(meal.loggedAt);

    var cached = _hiveService.getCachedMeals(key);
    cached.removeWhere((m) => m['id'] == meal.id);
    cached.add({...meal.toMap(), 'id': meal.id});
    await _hiveService.cacheMeals(key, cached);

    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mealsCache.putIfAbsent(key, () => []);
      _mealsCache[key]!.add(meal);
      return meal.id;
    }

    try {
      await _databaseService.addDocument(collection: _mealCollection, data: meal.toMap());
    } catch (_) {}
    return meal.id;
  }

  Future<List<MealModel>> getMealsForDate(String userId, DateTime date) async {
    final key = _dateKey(date);

    // In mock mode, always include mock meals along with user-added meals
    if (useMockData) {
       final mockMeals = _mealsCache[key] ?? [];
       
       // Also get user-added meals from Hive cache
       var cached = _hiveService.getCachedMeals(key);
       
       // Merge mock meals with user-added meals (avoid duplicates by id)
       final allMeals = <String, MealModel>{};
       
       // Add mock meals first
       for (final m in mockMeals) {
         allMeals[m.id] = m;
       }
       
       // Add/override with cached user meals
       for (final m in cached) {
         final meal = MealModel.fromMap(m, m['id'] ?? '');
         allMeals[meal.id] = meal;
       }
       
       final result = allMeals.values
         .where((m) => m.userId == userId || m.userId == 'demo_user_001')
         .toList()
         ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
       
       return result;
    }

    // Production mode: check Hive cache first
    var cached = _hiveService.getCachedMeals(key);
    final localMeals = cached.map((m) => MealModel.fromMap(m, m['id'] ?? '')).toList()
       ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    try {
      final docs = await _databaseService.queryRange(
        collection: _mealCollection, field: 'loggedAt',
        start: startOfDay.toIso8601String(), end: endOfDay.toIso8601String(),
      );
      if (docs.isNotEmpty) {
        final meals = docs.map((e) => MealModel.fromMap(e.value, e.key)).where((m) => m.userId == userId).toList()
          ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
        await _hiveService.cacheMeals(key, meals.map((m) => {...m.toMap(), 'id': m.id}).toList());
        return meals;
      }
    } catch (_) {}
    return localMeals;
  }

  Future<Map<String, List<MealModel>>> getMealsGroupedByCategory(String userId, DateTime date) async {
    final meals = await getMealsForDate(userId, date);
    final grouped = <String, List<MealModel>>{};
    for (final meal in meals) {
      grouped.putIfAbsent(meal.category, () => []).add(meal);
    }
    return grouped;
  }

  Future<void> deleteMeal(String mealId, String userId, DateTime date) async {
    final key = _dateKey(date);
    var cached = _hiveService.getCachedMeals(key);
    cached.removeWhere((m) => m['id'] == mealId);
    await _hiveService.cacheMeals(key, cached);

    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      _mealsCache[key]?.removeWhere((m) => m.id == mealId);
      return;
    }

    try { await _databaseService.deleteDocument(collection: _mealCollection, docId: mealId); } catch (_) {}
  }

  Future<DailyNutrition> getDailyNutrition(String userId, DateTime date) async {
    final meals = await getMealsForDate(userId, date);
    final water = await getWaterIntake(userId, date);
    return DailyNutrition.fromMeals(date, meals, water);
  }

  Future<List<DailyNutrition>> getNutritionHistory(String userId, int days) async {
    final results = <DailyNutrition>[];
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      results.add(await getDailyNutrition(userId, date));
    }
    return results;
  }

  Future<Map<String, double>> getAverageMacros(String userId, int days) async {
    final history = await getNutritionHistory(userId, days);
    if (history.isEmpty) return {'calories': 0, 'protein': 0, 'carbs': 0, 'fats': 0};
    final n = history.length.toDouble();
    return {
      'calories': history.fold(0.0, (s, d) => s + d.totalCalories) / n,
      'protein': history.fold(0.0, (s, d) => s + d.totalProtein) / n,
      'carbs': history.fold(0.0, (s, d) => s + d.totalCarbs) / n,
      'fats': history.fold(0.0, (s, d) => s + d.totalFats) / n,
    };
  }

  Future<double> getRemainingCalories(String userId) async {
    final daily = await getDailyNutrition(userId, DateTime.now());
    final goal = _prefsService.dailyCalorieGoal.toDouble();
    return (goal - daily.totalCalories).clamp(0, double.infinity);
  }

  // ===========================================================================
  // WATER TRACKING
  // ===========================================================================

  Future<double> getWaterIntake(String userId, DateTime date) async {
    final key = _dateKey(date);
    final cacheKey = 'water_${userId}_$key';

    var cached = _hiveService.get(cacheKey);
    if (cached != null) return (cached as num).toDouble();

    if (useMockData) {
      double w = _waterCache[key] ?? 0.0;
      await _hiveService.put(cacheKey, w);
      return w;
    }

    try {
      final doc = await _databaseService.getDocument(collection: _waterCollection, docId: '${userId}_$key');
      final value = (doc?['amountMl'] as num?)?.toDouble() ?? 0.0;
      await _hiveService.put(cacheKey, value);
      return value;
    } catch (_) {
      return 0.0;
    }
  }

  Future<double> addWater(String userId, DateTime date, double amountMl) async {
    final key = _dateKey(date);
    final cacheKey = 'water_${userId}_$key';
    final current = await getWaterIntake(userId, date);
    final updated = current + amountMl;

    await _hiveService.put(cacheKey, updated);

    if (useMockData) {
      _waterCache[key] = updated;
      return updated;
    }

    try {
      await _databaseService.setDocument(
        collection: _waterCollection, docId: '${userId}_$key',
        data: { 'userId': userId, 'date': key, 'amountMl': updated, 'updatedAt': DateTime.now().toIso8601String() },
      );
    } catch (_) {}
    return updated;
  }

  Future<double> removeWater(String userId, DateTime date, double amountMl) async {
    final key = _dateKey(date);
    final cacheKey = 'water_${userId}_$key';
    final current = await getWaterIntake(userId, date);
    final updated = (current - amountMl).clamp(0.0, double.infinity);

    await _hiveService.put(cacheKey, updated);

    if (useMockData) {
      _waterCache[key] = updated;
      return updated;
    }

    try {
      await _databaseService.setDocument(
        collection: _waterCollection, docId: '${userId}_$key',
        data: { 'userId': userId, 'date': key, 'amountMl': updated, 'updatedAt': DateTime.now().toIso8601String() },
      );
    } catch (_) {}
    return updated;
  }

  double get dailyWaterGoalMl => _prefsService.dailyWaterGoalMl;

  Future<void> setDailyWaterGoalMl(double ml) => _prefsService.setDailyWaterGoalMl(ml);

  Future<double> getWaterProgress(String userId, DateTime date) async {
    final intake = await getWaterIntake(userId, date);
    return (intake / dailyWaterGoalMl).clamp(0.0, 1.0);
  }

  // ===========================================================================
  // CALORIE GOAL
  // ===========================================================================

  int get dailyCalorieGoal => _prefsService.dailyCalorieGoal;

  Future<void> setDailyCalorieGoal(int calories) => _prefsService.setDailyCalorieGoal(calories);

  List<String> get mealCategories => const ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository(
    databaseService: ref.watch(databaseServiceProvider),
    hiveService: ref.watch(hiveServiceProvider),
    prefsService: ref.watch(preferencesServiceProvider),
    useMockData: SupabaseConfig.useMockData,
  );
});
