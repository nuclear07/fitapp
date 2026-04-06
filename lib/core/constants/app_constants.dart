/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'FitPro';
  static const String appVersion = '1.0.0';

  // Default fitness values
  static const double defaultDailyCalorieGoal = 2000;
  static const double defaultWaterGoalMl = 2500;
  static const int defaultDailyStepGoal = 10000;

  // Macro default percentages
  static const double defaultProteinPercent = 0.30;
  static const double defaultCarbsPercent = 0.45;
  static const double defaultFatPercent = 0.25;

  // Hive box names
  static const String settingsBox = 'settings';
  static const String workoutCacheBox = 'workoutCache';
  static const String nutritionCacheBox = 'nutritionCache';
  static const String userCacheBox = 'userCache';

  // Difficulty levels
  static const List<String> difficultyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Workout categories
  static const List<String> workoutCategories = [
    'Strength',
    'Cardio',
    'HIIT',
    'Yoga',
    'Stretching',
  ];

  // Meal categories
  static const List<String> mealCategories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
  ];

  // Activity levels
  static const List<String> activityLevels = [
    'Sedentary',
    'Lightly Active',
    'Moderately Active',
    'Very Active',
    'Super Active',
  ];

  // Fitness goals
  static const List<String> fitnessGoals = [
    'Lose Weight',
    'Build Muscle',
    'Stay Fit',
    'Gain Weight',
    'Improve Flexibility',
    'Increase Endurance',
  ];

  // Motivational quotes
  static const List<String> motivationalQuotes = [
    "The only bad workout is the one that didn't happen.",
    "Your body can stand almost anything. It's your mind you have to convince.",
    "Fitness is not about being better than someone else. It's about being better than you used to be.",
    "Don't limit your challenges. Challenge your limits.",
    "The pain you feel today will be the strength you feel tomorrow.",
    "Success starts with self-discipline.",
    "Push harder than yesterday if you want a different tomorrow.",
    "Wake up with determination. Go to bed with satisfaction.",
    "It never gets easier, you just get stronger.",
    "The body achieves what the mind believes.",
    "Sweat is just fat crying.",
    "No pain, no gain. Shut up and train.",
    "Strive for progress, not perfection.",
    "Your health is an investment, not an expense.",
    "Make yourself proud.",
  ];
}
