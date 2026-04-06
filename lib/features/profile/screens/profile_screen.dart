import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/providers/theme_provider.dart';
import 'package:fitpro/providers/user_provider.dart';
import 'package:fitpro/providers/workout_provider.dart';
import 'package:fitpro/routing/route_names.dart';

/// Profile tab with iOS-style minimalist design.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(userProfileProvider.notifier).loadProfile();
      ref.read(workoutHistoryProvider.notifier).loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final userState = ref.watch(userProfileProvider);
    final workoutHistory = ref.watch(workoutHistoryProvider);
    final darkMode = ref.watch(themeProvider);

    if (userState.isLoading && userState.user == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
        body: const Center(child: CupertinoActivityIndicator()),
      );
    }

    final user = userState.user;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        slivers: [
          // ─── iOS-style Large Title App Bar ─────────────────
          CupertinoSliverNavigationBar(
            largeTitle: Text(
              'Profile',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            backgroundColor: isDark 
                ? AppColors.backgroundDark.withValues(alpha: 0.9) 
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.pushNamed(RouteNames.settings),
              child: Icon(
                CupertinoIcons.gear,
                color: AppColors.primary,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 8),

                // ─── Profile Header Card ─────────────────────────
                _IOSGroupedContainer(
                  isDark: isDark,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Avatar
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: isDark ? AppColors.grey700 : AppColors.grey200,
                            backgroundImage: user?.profileImage != null
                                ? NetworkImage(user!.profileImage!)
                                : null,
                            child: user?.profileImage == null
                                ? Icon(
                                    CupertinoIcons.person_fill,
                                    size: 32,
                                    color: isDark ? AppColors.grey500 : AppColors.grey400,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          // Name & email
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'User',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: isDark 
                                        ? AppColors.textPrimaryDark 
                                        : AppColors.textPrimaryLight,
                                  ),
                                ),
                                Text(
                                  user?.email ?? '',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark 
                                        ? AppColors.textSecondaryDark 
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Edit button
                          CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => context.pushNamed(RouteNames.editProfile),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                CupertinoIcons.pencil,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ─── Stats Row ───────────────────────────────────
                _IOSGroupedContainer(
                  isDark: isDark,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          _StatItem(
                            value: '${workoutHistory.sessions.length}',
                            label: 'Workouts',
                            isDark: isDark,
                          ),
                          _VerticalDivider(isDark),
                          _StatItem(
                            value: '${workoutHistory.stats['streak'] ?? 0}',
                            label: 'Day Streak',
                            isDark: isDark,
                          ),
                          _VerticalDivider(isDark),
                          _StatItem(
                            value: _formatCalories(
                              workoutHistory.sessions.fold<double>(
                                0, (s, e) => s + e.caloriesBurned
                              ).toInt()
                            ),
                            label: 'Calories',
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── Preferences Section ─────────────────────────
                _SectionHeader('PREFERENCES', isDark),
                _IOSGroupedContainer(
                  isDark: isDark,
                  children: [
                    _IOSToggleRow(
                      icon: CupertinoIcons.moon_fill,
                      iconColor: AppColors.iosSystemIndigo,
                      title: 'Dark Mode',
                      value: darkMode,
                      onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
                      isDark: isDark,
                    ),
                    _IOSDivider(isDark),
                    _IOSNavRow(
                      icon: CupertinoIcons.bell_fill,
                      iconColor: AppColors.iosSystemRed,
                      title: 'Notifications',
                      onTap: () => context.pushNamed(RouteNames.settings),
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── About Section ───────────────────────────────
                _SectionHeader('ABOUT', isDark),
                _IOSGroupedContainer(
                  isDark: isDark,
                  children: [
                    _IOSNavRow(
                      icon: CupertinoIcons.shield_fill,
                      iconColor: AppColors.iosSystemGreen,
                      title: 'Privacy Policy',
                      onTap: () => _showInfoSheet(
                        context, 
                        'Privacy Policy',
                        'Your data stays on your device. FitPro does not sell or share personal information with third parties.',
                        isDark,
                      ),
                      isDark: isDark,
                    ),
                    _IOSDivider(isDark),
                    _IOSNavRow(
                      icon: CupertinoIcons.doc_text_fill,
                      iconColor: AppColors.iosSystemBlue,
                      title: 'Terms & Conditions',
                      onTap: () => _showInfoSheet(
                        context, 
                        'Terms & Conditions',
                        'By using FitPro you agree to our terms of service. This app is for informational purposes only and is not a substitute for professional medical advice.',
                        isDark,
                      ),
                      isDark: isDark,
                    ),
                    _IOSDivider(isDark),
                    _IOSNavRow(
                      icon: CupertinoIcons.info_circle_fill,
                      iconColor: AppColors.iosSystemTeal,
                      title: 'About App',
                      trailing: Text(
                        'v${AppConstants.appVersion}',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: isDark ? AppColors.grey500 : AppColors.grey600,
                        ),
                      ),
                      onTap: () => _showAboutSheet(context, isDark),
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── Account Section ─────────────────────────────
                _SectionHeader('ACCOUNT', isDark),
                _IOSGroupedContainer(
                  isDark: isDark,
                  children: [
                    _IOSNavRow(
                      icon: CupertinoIcons.trash_fill,
                      iconColor: AppColors.iosSystemRed,
                      title: 'Delete Account',
                      titleColor: AppColors.iosSystemRed,
                      showChevron: false,
                      onTap: () => _confirmDeleteAccount(context, isDark),
                      isDark: isDark,
                    ),
                    _IOSDivider(isDark),
                    _IOSNavRow(
                      icon: CupertinoIcons.square_arrow_right,
                      iconColor: AppColors.iosSystemRed,
                      title: 'Sign Out',
                      titleColor: AppColors.iosSystemRed,
                      showChevron: false,
                      onTap: () => _confirmLogout(context, isDark),
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCalories(int cal) {
    if (cal >= 1000) {
      return '${(cal / 1000).toStringAsFixed(1)}k';
    }
    return '$cal';
  }

  void _showInfoSheet(BuildContext context, String title, String body, bool isDark) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        message: Text(body, style: GoogleFonts.poppins(fontSize: 14, height: 1.5)),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text('Done', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  void _showAboutSheet(BuildContext context, bool isDark) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(CupertinoIcons.flame_fill, color: AppColors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Text(AppConstants.appName, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            'Version ${AppConstants.appVersion}\n\nYour personal fitness companion. Track workouts, nutrition, and progress all in one place.',
            style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, bool isDark) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Sign Out', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Are you sure you want to sign out?',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
              context.goNamed(RouteNames.login);
            },
            child: Text('Sign Out', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, bool isDark) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Delete Account', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'This action is irreversible. All your data will be permanently deleted.',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Account deletion requested.', style: GoogleFonts.poppins()),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            child: Text('Delete', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionHeader(this.title, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.grey500 : AppColors.grey600,
          letterSpacing: -0.08,
        ),
      ),
    );
  }
}

class _IOSGroupedContainer extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _IOSGroupedContainer({
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: children),
    );
  }
}

class _IOSDivider extends StatelessWidget {
  final bool isDark;

  const _IOSDivider(this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 56),
      child: Divider(
        height: 1,
        thickness: 0.5,
        color: isDark ? AppColors.grey700 : AppColors.grey200,
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final bool isDark;

  const _StatItem({
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final bool isDark;

  const _VerticalDivider(this.isDark);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      width: 0.5,
      color: isDark ? AppColors.grey700 : AppColors.grey300,
    );
  }
}

class _IOSToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  const _IOSToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, color: AppColors.white, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _IOSNavRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback onTap;
  final bool isDark;

  const _IOSNavRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleColor,
    this.trailing,
    this.showChevron = true,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, color: AppColors.white, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: titleColor ?? 
                      (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: isDark ? AppColors.grey600 : AppColors.grey400,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
