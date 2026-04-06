import 'dart:math';

/// Utility helper functions used throughout the app.
class Helpers {
  Helpers._();

  /// Calculate BMI from weight (kg) and height (cm).
  static double calculateBMI(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  /// Get BMI category label.
  static String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  /// Calculate daily calorie needs using Mifflin-St Jeor equation.
  /// [gender] should be 'Male' or 'Female'.
  static double calculateDailyCalories({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String activityLevel,
  }) {
    double bmr;
    if (gender == 'Male') {
      bmr = (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else {
      bmr = (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }

    // Activity multiplier
    final multipliers = {
      'Sedentary': 1.2,
      'Lightly Active': 1.375,
      'Moderately Active': 1.55,
      'Very Active': 1.725,
      'Super Active': 1.9,
    };
    return bmr * (multipliers[activityLevel] ?? 1.55);
  }

  /// Calculate macro grams from total calories.
  static Map<String, double> calculateMacros(double totalCalories) {
    return {
      'protein': (totalCalories * 0.30) / 4, // 4 cal per gram
      'carbs': (totalCalories * 0.45) / 4,
      'fat': (totalCalories * 0.25) / 9, // 9 cal per gram
    };
  }

  /// Estimate calories burned based on exercise type and duration.
  static double estimateCaloriesBurned({
    required double weightKg,
    required int durationMinutes,
    required double metValue,
  }) {
    // MET formula: Calories = MET × weight(kg) × duration(hours)
    return metValue * weightKg * (durationMinutes / 60);
  }

  /// Get a random motivational quote.
  static String getRandomQuote(List<String> quotes) {
    final random = Random();
    return quotes[random.nextInt(quotes.length)];
  }

  /// Format duration in seconds to mm:ss.
  static String formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Calculate workout streak from a list of workout dates.
  static int calculateStreak(List<DateTime> workoutDates) {
    if (workoutDates.isEmpty) return 0;

    final sorted = workoutDates.toList()..sort((a, b) => b.compareTo(a));
    int streak = 1;
    for (int i = 0; i < sorted.length - 1; i++) {
      final diff = sorted[i].difference(sorted[i + 1]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  /// Generate greeting based on time of day.
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Calculate water intake goal based on weight.
  static double calculateWaterGoal(double weightKg) {
    // Roughly 35ml per kg of body weight.
    return weightKg * 35;
  }
}
