import 'food_model.dart';

/// Model representing a meal entry in the nutrition log.
class MealModel {
  final String id;
  final String userId;
  final String category; // Breakfast, Lunch, Dinner, Snacks
  final FoodModel food;
  final double servings;
  final DateTime loggedAt;

  const MealModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.food,
    this.servings = 1.0,
    required this.loggedAt,
  });

  /// Total calories for this meal entry.
  double get totalCalories => food.calories * servings;
  double get totalProtein => food.protein * servings;
  double get totalCarbs => food.carbs * servings;
  double get totalFats => food.fats * servings;

  factory MealModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedLoggedAt;
    try {
      parsedLoggedAt = DateTime.parse(map['loggedAt'] ?? DateTime.now().toIso8601String());
    } catch (_) {
      parsedLoggedAt = DateTime.now();
    }

    return MealModel(
      id: id,
      userId: map['userId'] ?? '',
      category: map['category'] ?? 'Snacks',
      food: FoodModel.fromMap(map['food'] as Map<String, dynamic>, map['foodId'] ?? ''),
      servings: (map['servings'] as num?)?.toDouble() ?? 1.0,
      loggedAt: parsedLoggedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'category': category,
      'food': food.toMap(),
      'foodId': food.id,
      'servings': servings,
      'loggedAt': loggedAt.toIso8601String(),
    };
  }
}

/// Daily nutrition summary.
class DailyNutrition {
  final DateTime date;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final double waterIntakeMl;
  final List<MealModel> meals;

  const DailyNutrition({
    required this.date,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFats = 0,
    this.waterIntakeMl = 0,
    this.meals = const [],
  });

  /// Calculate totals from meals list.
  factory DailyNutrition.fromMeals(DateTime date, List<MealModel> meals, double waterMl) {
    double cal = 0, pro = 0, carb = 0, fat = 0;
    for (final meal in meals) {
      cal += meal.totalCalories;
      pro += meal.totalProtein;
      carb += meal.totalCarbs;
      fat += meal.totalFats;
    }
    return DailyNutrition(
      date: date,
      totalCalories: cal,
      totalProtein: pro,
      totalCarbs: carb,
      totalFats: fat,
      waterIntakeMl: waterMl,
      meals: meals,
    );
  }
}
