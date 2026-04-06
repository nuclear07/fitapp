import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/models/food_model.dart';
import 'package:fitpro/models/meal_model.dart';
import 'package:fitpro/repositories/nutrition_repository.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/services/api/openfoodfacts_api_service.dart';

// =============================================================================
// DAILY NUTRITION
// =============================================================================

class DailyNutritionState {
  final List<MealModel> meals;
  final Map<String, List<MealModel>> mealsByCategory;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final double calorieGoal;
  final double remainingCalories;
  final bool isLoading;
  final String? error;
  final DateTime date;

  const DailyNutritionState({
    this.meals = const [],
    this.mealsByCategory = const {},
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFats = 0,
    this.calorieGoal = 2000,
    this.remainingCalories = 2000,
    this.isLoading = false,
    this.error,
    DateTime? date,
  }) : date = date ?? const _DefaultDate();

  DailyNutritionState copyWith({
    List<MealModel>? meals,
    Map<String, List<MealModel>>? mealsByCategory,
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFats,
    double? calorieGoal,
    double? remainingCalories,
    bool? isLoading,
    String? error,
    DateTime? date,
    bool clearError = false,
  }) {
    return DailyNutritionState(
      meals: meals ?? this.meals,
      mealsByCategory: mealsByCategory ?? this.mealsByCategory,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFats: totalFats ?? this.totalFats,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      remainingCalories: remainingCalories ?? this.remainingCalories,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      date: date ?? this.date,
    );
  }
}

/// Sentinel class so `date` has a non-null default without calling DateTime.now()
/// in the const constructor.
class _DefaultDate implements DateTime {
  const _DefaultDate();

  DateTime get _now => DateTime.now();

  @override
  dynamic noSuchMethod(Invocation invocation) => _now.noSuchMethod(invocation);
}

class DailyNutritionNotifier extends StateNotifier<DailyNutritionState> {
  final NutritionRepository _repo;
  final Ref _ref;

  DailyNutritionNotifier(this._repo, this._ref)
      : super(DailyNutritionState(date: DateTime.now()));

  String get _userId {
    final authState = _ref.read(authProvider);
    return authState.user?.id ?? 'demo_user_001';
  }

  /// Loads today's nutrition data.
  Future<void> loadToday() async {
    await loadForDate(DateTime.now());
  }

  /// Loads nutrition data for a specific date.
  Future<void> loadForDate(DateTime date) async {
    state = state.copyWith(isLoading: true, clearError: true, date: date);
    try {
      final daily = await _repo.getDailyNutrition(_userId, date);
      final grouped = await _repo.getMealsGroupedByCategory(_userId, date);
      final calorieGoal = _repo.dailyCalorieGoal.toDouble();

      state = state.copyWith(
        meals: daily.meals,
        mealsByCategory: grouped,
        totalCalories: daily.totalCalories,
        totalProtein: daily.totalProtein,
        totalCarbs: daily.totalCarbs,
        totalFats: daily.totalFats,
        calorieGoal: calorieGoal,
        remainingCalories: (calorieGoal - daily.totalCalories).clamp(0, double.infinity),
        isLoading: false,
        date: date,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Logs a new meal and refreshes the daily summary.
  Future<void> logMeal(MealModel meal) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.logMeal(meal);
      await loadForDate(state.date);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Deletes a meal and refreshes the daily summary.
  Future<void> deleteMeal(String mealId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.deleteMeal(mealId, _userId, state.date);
      await loadForDate(state.date);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Updates the daily calorie goal.
  Future<void> updateCalorieGoal(double goal) async {
    await _repo.setDailyCalorieGoal(goal.toInt());
    state = state.copyWith(
      calorieGoal: goal,
      remainingCalories: (goal - state.totalCalories).clamp(0, double.infinity),
    );
  }
}

final dailyNutritionProvider =
    StateNotifierProvider<DailyNutritionNotifier, DailyNutritionState>((ref) {
  final repo = ref.watch(nutritionRepositoryProvider);
  return DailyNutritionNotifier(repo, ref);
});

// =============================================================================
// WATER INTAKE
// =============================================================================

class WaterIntakeState {
  final double currentMl;
  final double goalMl;
  final double progress; // 0.0 – 1.0
  final bool isLoading;

  const WaterIntakeState({
    this.currentMl = 0,
    this.goalMl = 2500,
    this.progress = 0,
    this.isLoading = false,
  });

  int get glassesConsumed => (currentMl / 250).floor();
  int get glassesGoal => (goalMl / 250).ceil();

  WaterIntakeState copyWith({
    double? currentMl,
    double? goalMl,
    double? progress,
    bool? isLoading,
  }) {
    return WaterIntakeState(
      currentMl: currentMl ?? this.currentMl,
      goalMl: goalMl ?? this.goalMl,
      progress: progress ?? this.progress,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WaterIntakeNotifier extends StateNotifier<WaterIntakeState> {
  final NutritionRepository _repo;
  final Ref _ref;

  WaterIntakeNotifier(this._repo, this._ref) : super(const WaterIntakeState());

  String get _userId {
    final authState = _ref.read(authProvider);
    return authState.user?.id ?? 'demo_user_001';
  }

  /// Loads today's water intake.
  Future<void> loadToday() async {
    state = state.copyWith(isLoading: true);
    try {
      final now = DateTime.now();
      final current = await _repo.getWaterIntake(_userId, now);
      final goal = _repo.dailyWaterGoalMl;
      final progress = (current / goal).clamp(0.0, 1.0);

      state = state.copyWith(
        currentMl: current,
        goalMl: goal,
        progress: progress,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Adds one glass (250 mL) of water.
  Future<void> addGlass() async {
    await _addWater(250);
  }

  /// Adds a custom amount of water in mL.
  Future<void> addWater(double amountMl) async {
    await _addWater(amountMl);
  }

  /// Removes one glass (250 mL) of water.
  Future<void> removeGlass() async {
    await _removeWater(250);
  }

  /// Removes a custom amount of water in mL.
  Future<void> removeWater(double amountMl) async {
    await _removeWater(amountMl);
  }

  Future<void> _addWater(double amountMl) async {
    try {
      final now = DateTime.now();
      final updated = await _repo.addWater(_userId, now, amountMl);
      final goal = _repo.dailyWaterGoalMl;
      state = state.copyWith(
        currentMl: updated,
        goalMl: goal,
        progress: (updated / goal).clamp(0.0, 1.0),
      );
    } catch (_) {
      // Silently fail – water add is non-critical.
    }
  }

  Future<void> _removeWater(double amountMl) async {
    try {
      final now = DateTime.now();
      final updated = await _repo.removeWater(_userId, now, amountMl);
      final goal = _repo.dailyWaterGoalMl;
      state = state.copyWith(
        currentMl: updated,
        goalMl: goal,
        progress: (updated / goal).clamp(0.0, 1.0),
      );
    } catch (_) {
      // Silently fail.
    }
  }

  /// Updates the daily water goal.
  Future<void> updateWaterGoal(double goalMl) async {
    await _repo.setDailyWaterGoalMl(goalMl);
    state = state.copyWith(
      goalMl: goalMl,
      progress: (state.currentMl / goalMl).clamp(0.0, 1.0),
    );
  }
}

final waterIntakeProvider =
    StateNotifierProvider<WaterIntakeNotifier, WaterIntakeState>((ref) {
  final repo = ref.watch(nutritionRepositoryProvider);
  return WaterIntakeNotifier(repo, ref);
});

// =============================================================================
// FOOD SEARCH
// =============================================================================

class FoodSearchState {
  final List<FoodModel> results;
  final bool isLoading;
  final String query;

  const FoodSearchState({
    this.results = const [],
    this.isLoading = false,
    this.query = '',
  });

  FoodSearchState copyWith({
    List<FoodModel>? results,
    bool? isLoading,
    String? query,
  }) {
    return FoodSearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
    );
  }
}

class FoodSearchNotifier extends StateNotifier<FoodSearchState> {
  final NutritionRepository _repo;
  final OpenFoodFactsApiService _apiService;

  FoodSearchNotifier(this._repo, this._apiService) : super(const FoodSearchState());

  /// Searches for food items by name – hits the live API first, then falls back to local.
  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, query: query);
    try {
      // 1. Try OpenFoodFacts API
      var results = await _apiService.searchFood(query, limit: 20);

      // 2. Merge with local results
      final localResults = await _repo.searchFood(query);
      final apiNames = results.map((f) => f.name.toLowerCase()).toSet();
      for (final local in localResults) {
        if (!apiNames.contains(local.name.toLowerCase())) {
          results.add(local);
        }
      }

      state = state.copyWith(results: results, isLoading: false);
    } catch (_) {
      // Fallback to local only
      try {
        final results = await _repo.searchFood(query);
        state = state.copyWith(results: results, isLoading: false);
      } catch (_) {
        state = state.copyWith(isLoading: false, results: []);
      }
    }
  }

  /// Loads popular foods from API + local items.
  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, query: '');
    
    // 1. First load local items to show something immediately
    List<FoodModel> localItems = [];
    try {
      localItems = await _repo.getAllFoodItems();
    } catch (_) {
      // If local items fail, continue with empty list
    }
    
    // Always show local items first (even if empty, stop loading)
    state = state.copyWith(results: localItems, isLoading: false);
    
    // 2. Then try to get popular from API in background (optional enhancement)
    // Skip API call for now to ensure local items are always visible
    // The API can be slow and cause confusion
    if (localItems.isEmpty) {
      try {
        final apiResults = await _apiService.fetchPopularFoods();
        
        if (apiResults.isNotEmpty) {
          state = state.copyWith(results: apiResults, isLoading: false);
        }
      } catch (_) {
        // API failed - keep empty state
      }
    }
  }

  /// Adds a custom food and refreshes search cache.
  Future<void> addCustomFood(FoodModel food) async {
    await _repo.addCustomFood(food);
  }

  /// Clears search results.
  void clear() {
    state = const FoodSearchState();
  }
}

final _openFoodFactsProvider = Provider((ref) => OpenFoodFactsApiService());

final foodSearchProvider =
    StateNotifierProvider<FoodSearchNotifier, FoodSearchState>((ref) {
  final repo = ref.watch(nutritionRepositoryProvider);
  final api = ref.watch(_openFoodFactsProvider);
  return FoodSearchNotifier(repo, api);
});

// =============================================================================
// NUTRITION HISTORY
// =============================================================================

class NutritionHistoryState {
  final List<DailyNutritionSummary> history;
  final bool isLoading;
  final String? error;

  const NutritionHistoryState({
    this.history = const [],
    this.isLoading = false,
    this.error,
  });

  NutritionHistoryState copyWith({
    List<DailyNutritionSummary>? history,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return NutritionHistoryState(
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class DailyNutritionSummary {
  final DateTime date;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final double water;

  const DailyNutritionSummary({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.water,
  });
}

class NutritionHistoryNotifier extends StateNotifier<NutritionHistoryState> {
  final NutritionRepository _repo;
  final Ref _ref;

  NutritionHistoryNotifier(this._repo, this._ref) : super(const NutritionHistoryState());

  String get _userId {
    final authState = _ref.read(authProvider);
    return authState.user?.id ?? 'demo_user_001';
  }

  /// Loads nutrition history for the last [days] days.
  Future<void> loadHistory({int days = 7}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final history = await _repo.getNutritionHistory(_userId, days);
      final summaries = history.map((d) => DailyNutritionSummary(
        date: d.date,
        calories: d.totalCalories,
        protein: d.totalProtein,
        carbs: d.totalCarbs,
        fats: d.totalFats,
        water: d.waterIntakeMl,
      )).toList();
      
      state = state.copyWith(history: summaries, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final nutritionHistoryProvider =
    StateNotifierProvider<NutritionHistoryNotifier, NutritionHistoryState>((ref) {
  final repo = ref.watch(nutritionRepositoryProvider);
  return NutritionHistoryNotifier(repo, ref);
});
