import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/services/local/preferences_service.dart';

/// Animated splash screen shown on app launch.
///
/// Displays the FitPro logo with a fade-in animation, checks the current
/// authentication state after 2 seconds, then navigates to:
///   - **Home** if the user is already authenticated.
///   - **Onboarding** if it has not been completed yet.
///   - **Login** otherwise.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Defer to a post-frame callback so we never modify providers
    // while the widget tree is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAndNavigate();
    });
  }

  Future<void> _initAndNavigate() async {
    // Check auth status in background while animation plays.
    await ref.read(authProvider.notifier).checkAuthStatus();

    // Ensure the splash stays visible for at least 2 seconds.
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final authState = ref.read(authProvider);
    final prefs = ref.read(preferencesServiceProvider);

    if (authState.isAuthenticated) {
      context.goNamed(RouteNames.home);
    } else if (!prefs.isOnboardingCompleted) {
      context.goNamed(RouteNames.onboarding);
    } else {
      context.goNamed(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Logo Icon ──────────────────────────────────────────────
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.fitness_center_rounded,
                size: 64,
                color: AppColors.white,
              ),
            )
                .animate()
                .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                .scale(
                  begin: const Offset(0.6, 0.6),
                  end: const Offset(1.0, 1.0),
                  duration: 800.ms,
                  curve: Curves.easeOut,
                ),

            const SizedBox(height: 24),

            // ── App Name ───────────────────────────────────────────────
            Text(
              AppConstants.appName,
              style: context.textTheme.headlineLarge?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0, duration: 600.ms),

            const SizedBox(height: 8),

            // ── Tagline ────────────────────────────────────────────────
            Text(
              'Your Fitness Companion',
              style: context.textTheme.bodyLarge?.copyWith(
                color: AppColors.white.withOpacity(0.8),
                letterSpacing: 1,
              ),
            )
                .animate()
                .fadeIn(delay: 700.ms, duration: 600.ms),

            const SizedBox(height: 48),

            // ── Loading Indicator ──────────────────────────────────────
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
              ),
            )
                .animate()
                .fadeIn(delay: 1000.ms, duration: 400.ms),
          ],
        ),
      ),
    );
  }
}
