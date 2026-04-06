/// Centralized route name constants for the FitPro app.
///
/// Use these names with `GoRouter.goNamed()` / `context.pushNamed()`.
class RouteNames {
  RouteNames._();

  // ── Top-level ──────────────────────────────────────────────────────────
  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgot-password';

  // ── Main Shell Tabs ────────────────────────────────────────────────────
  static const String home = 'home';
  static const String workouts = 'workouts';
  static const String nutrition = 'nutrition';
  static const String progress = 'progress';
  static const String profile = 'profile';

  // ── Workout Sub-routes ─────────────────────────────────────────────────
  static const String workoutDetail = 'workout-detail';
  static const String workoutSession = 'workout-session';
  static const String workoutHistory = 'workout-history';
  static const String workoutFavorites = 'workout-favorites';
  static const String customWorkout = 'custom-workout';
  static const String workoutEditor = 'workout-editor';

  // ── Nutrition Sub-routes ───────────────────────────────────────────────
  static const String foodSearch = 'food-search';
  static const String addMeal = 'add-meal';
  static const String mealDetail = 'meal-detail';
  static const String nutritionHistory = 'nutrition-history';

  // ── Progress Sub-routes ────────────────────────────────────────────────
  static const String achievements = 'achievements';
  static const String addProgress = 'add-progress';

  // ── Profile Sub-routes ─────────────────────────────────────────────────
  static const String editProfile = 'edit-profile';
  static const String settings = 'settings';
  static const String notifications = 'notifications';
  static const String profileDetails = 'profile-details';
}
