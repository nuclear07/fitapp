import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/services/local/preferences_service.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/shell/main_shell.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/features/auth/screens/splash_screen.dart';
import 'package:fitpro/features/auth/screens/onboarding_screen.dart';
import 'package:fitpro/features/auth/screens/login_screen.dart';
import 'package:fitpro/features/auth/screens/register_screen.dart';
import 'package:fitpro/features/auth/screens/forgot_password_screen.dart';
import 'package:fitpro/features/home/screens/home_screen.dart';
import 'package:fitpro/features/workout/screens/workout_list_screen.dart';
import 'package:fitpro/features/workout/screens/workout_detail_screen.dart';
import 'package:fitpro/features/workout/screens/workout_session_screen.dart';
import 'package:fitpro/features/workout/screens/workout_history_screen.dart';
import 'package:fitpro/features/nutrition/screens/nutrition_screen.dart';
import 'package:fitpro/features/nutrition/screens/food_search_screen.dart';
import 'package:fitpro/features/nutrition/screens/add_meal_screen.dart';
import 'package:fitpro/features/progress/screens/progress_screen.dart';
import 'package:fitpro/features/progress/screens/achievements_screen.dart';
import 'package:fitpro/features/profile/screens/profile_screen.dart';
import 'package:fitpro/features/profile/screens/edit_profile_screen.dart';
import 'package:fitpro/features/profile/screens/settings_screen.dart';
import 'package:fitpro/features/nutrition/screens/nutrition_history_screen.dart';
import 'package:fitpro/features/notifications/screens/notifications_screen.dart';
import 'package:fitpro/features/workout/screens/custom_workout_screen.dart';
import 'package:fitpro/features/progress/screens/add_progress_screen.dart';
import 'package:fitpro/features/workout/screens/workout_favorites_screen.dart';

// =============================================================================
// GoRouter Configuration
// =============================================================================

final appRouterProvider = Provider<GoRouter>((ref) {
  // Read prefs once (already initialized).
  final prefsService = ref.read(preferencesServiceProvider);

  // Create a listenable that triggers re-evaluation whenever auth state changes.
  final authNotifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: authNotifier,

    // ── Redirect Logic ────────────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      // Read current auth state (non-watching, evaluated on each redirect).
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.isAuthenticated;
      final isLoading = authState.isLoading;
      final onboardingDone = prefsService.isOnboardingCompleted;

      final location = state.matchedLocation;
      final isSplash = location == '/splash';
      final isOnboarding = location == '/onboarding';
      final isAuthRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';

      // While splash is active, let it handle navigation itself.
      if (isSplash) return null;

      // If still loading auth, don't redirect.
      if (isLoading) return null;

      // Haven't completed onboarding yet → send there.
      if (!onboardingDone && !isOnboarding) return '/onboarding';

      // Not logged in but trying to access protected routes.
      if (!isLoggedIn && !isAuthRoute && !isOnboarding) return '/login';

      // Logged in but still on an auth page.
      if (isLoggedIn && isAuthRoute) return '/home';

      return null;
    },

    // ── Routes ────────────────────────────────────────────────────────────
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── Main Shell (Bottom Navigation) ──────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          // Tab 0 – Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),

          // Tab 1 – Workouts
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workouts',
                name: RouteNames.workouts,
                builder: (context, state) => const WorkoutListScreen(),
                routes: [
                  GoRoute(
                    path: 'detail/:workoutId',
                    name: RouteNames.workoutDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['workoutId']!;
                      return WorkoutDetailScreen(workoutId: id);
                    },
                  ),
                  GoRoute(
                    path: 'session/:workoutId',
                    name: RouteNames.workoutSession,
                    builder: (context, state) {
                      final id = state.pathParameters['workoutId']!;
                      return WorkoutSessionScreen(workoutId: id);
                    },
                  ),
                  GoRoute(
                    path: 'history',
                    name: RouteNames.workoutHistory,
                    builder: (context, state) =>
                        const WorkoutHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'favorites',
                    name: RouteNames.workoutFavorites,
                    builder: (context, state) =>
                        const WorkoutFavoritesScreen(),
                  ),
                  GoRoute(
                    path: 'custom',
                    name: RouteNames.customWorkout,
                    builder: (context, state) =>
                        const CustomWorkoutScreen(),
                  ),
                  GoRoute(
                    path: 'edit',
                    name: RouteNames.workoutEditor,
                    builder: (context, state) {
                      final workout = state.extra as WorkoutModel?;
                      return CustomWorkoutScreen(workoutToEdit: workout);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Tab 2 – Nutrition
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/nutrition',
                name: RouteNames.nutrition,
                builder: (context, state) => const NutritionScreen(),
                routes: [
                  GoRoute(
                    path: 'food-search',
                    name: RouteNames.foodSearch,
                    builder: (context, state) => const FoodSearchScreen(),
                  ),
                  GoRoute(
                    path: 'add-meal',
                    name: RouteNames.addMeal,
                    builder: (context, state) {
                      final category = state.extra as String?;
                      return AddMealScreen(initialCategory: category);
                    },
                  ),
                  GoRoute(
                    path: 'meal/:mealId',
                    name: RouteNames.mealDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['mealId']!;
                      return _PlaceholderPage(
                          title: 'Meal Detail', subtitle: id);
                    },
                  ),
                  GoRoute(
                    path: 'history',
                    name: RouteNames.nutritionHistory,
                    builder: (context, state) =>
                        const NutritionHistoryScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Tab 3 – Progress
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                name: RouteNames.progress,
                builder: (context, state) => const ProgressScreen(),
                routes: [
                  GoRoute(
                    path: 'achievements',
                    name: RouteNames.achievements,
                    builder: (context, state) =>
                        const AchievementsScreen(),
                  ),
                  GoRoute(
                    path: 'add',
                    name: RouteNames.addProgress,
                    builder: (context, state) =>
                        const AddProgressScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Tab 4 – Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: RouteNames.editProfile,
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    name: RouteNames.settings,
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    name: RouteNames.notifications,
                    builder: (context, state) =>
                        const NotificationsScreen(),
                  ),
                  GoRoute(
                    path: 'details',
                    name: RouteNames.profileDetails,
                    builder: (context, state) => const ProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// =============================================================================
// Auth change notifier for GoRouter refreshListenable.
// Notifies GoRouter to re-evaluate redirects when auth state changes.
// =============================================================================

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    // Listen to auth provider changes and notify GoRouter.
    // Schedule notification for the next microtask so it never fires during
    // the widget-tree build phase (which would throw in Riverpod).
    ref.listen<AuthState>(authProvider, (_, __) {
      Future.microtask(notifyListeners);
    });
  }
}

// =============================================================================
// Placeholder Page – Replace with actual screens as they are implemented.
// =============================================================================

class _PlaceholderPage extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _PlaceholderPage({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: Theme.of(context).textTheme.headlineMedium),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(subtitle!,
                    style: Theme.of(context).textTheme.bodyLarge),
              ),
          ],
        ),
      ),
    );
  }
}
