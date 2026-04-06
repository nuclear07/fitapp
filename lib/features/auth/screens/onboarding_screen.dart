import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/services/local/preferences_service.dart';

/// Model for a single onboarding page.
class _OnboardingPageData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });
}

/// Three-page onboarding flow introducing core FitPro features.
///
/// Uses a [PageView], smooth page-indicator dots, Skip / Next buttons,
/// and saves onboarding-complete status to [PreferencesService].
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      icon: Icons.fitness_center_rounded,
      title: 'Track Your Workouts',
      subtitle:
          'Log every rep, set, and session. Monitor your progress with '
          'detailed analytics and stay on top of your fitness journey.',
      iconColor: AppColors.primary,
    ),
    _OnboardingPageData(
      icon: Icons.restaurant_rounded,
      title: 'Monitor Nutrition',
      subtitle:
          'Scan barcodes, search foods, and track macros effortlessly. '
          'Get personalised meal recommendations to fuel your goals.',
      iconColor: AppColors.success,
    ),
    _OnboardingPageData(
      icon: Icons.emoji_events_rounded,
      title: 'Achieve Your Goals',
      subtitle:
          'Set targets, earn achievements, and celebrate milestones. '
          'FitPro keeps you motivated every step of the way.',
      iconColor: AppColors.warning,
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  // ── Navigation Helpers ──────────────────────────────────────────────────

  Future<void> _completeOnboarding() async {
    await ref.read(preferencesServiceProvider).setOnboardingCompleted(true);
    if (!mounted) return;
    context.goNamed(RouteNames.login);
  }

  void _nextPage() {
    if (_isLastPage) {
      _completeOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip Button ──────────────────────────────────────────
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 16),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    'Skip',
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: AppColors.grey600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // ── PageView ─────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemBuilder: (context, index) =>
                    _OnboardingPage(data: _pages[index], index: index),
              ),
            ),

            // ── Dots Indicator ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: AppColors.primary,
                  dotColor: AppColors.grey300,
                  dotHeight: 10,
                  dotWidth: 10,
                  expansionFactor: 3,
                  spacing: 8,
                ),
              ),
            ),

            // ── Next / Get Started Button ────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: FitProButton.primary(
                label: _isLastPage ? 'Get Started' : 'Next',
                onPressed: _nextPage,
                icon: _isLastPage
                    ? Icons.arrow_forward_rounded
                    : Icons.navigate_next_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Single Onboarding Page
// =============================================================================

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final int index;

  const _OnboardingPage({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Icon Circle ──────────────────────────────────────────
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  data.iconColor.withOpacity(0.2),
                  data.iconColor.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              data.icon,
              size: 80,
              color: data.iconColor,
            ),
          )
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(
                begin: const Offset(0.7, 0.7),
                end: const Offset(1.0, 1.0),
                duration: 500.ms,
                curve: Curves.easeOut,
              ),

          const SizedBox(height: 48),

          // ── Title ────────────────────────────────────────────────
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 500.ms)
              .slideY(begin: 0.2, end: 0, duration: 500.ms),

          const SizedBox(height: 16),

          // ── Subtitle ─────────────────────────────────────────────
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.isDarkMode
                  ? AppColors.iosLabelSecondaryDark
                  : AppColors.iosLabelSecondary,
              height: 1.6,
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 500.ms)
              .slideY(begin: 0.2, end: 0, duration: 500.ms),
        ],
      ),
    );
  }
}
