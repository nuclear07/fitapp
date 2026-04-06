import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/widgets/ios_widgets.dart';
import 'package:fitpro/models/notification_model.dart';

/// Notifications screen – iOS minimalist design.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late List<NotificationModel> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _mockNotifications();
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _notifications = _mockNotifications());
  }

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
    });
  }

  void _markRead(int index) {
    if (!_notifications[index].isRead) {
      setState(() {
        _notifications[index] =
            _notifications[index].copyWith(isRead: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final unread = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.iosGroupedBackgroundDark
          : AppColors.iosGroupedBackground,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(
              'Notifications',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            backgroundColor: isDark
                ? AppColors.iosGroupedBackgroundDark.withValues(alpha: 0.9)
                : AppColors.iosGroupedBackground.withValues(alpha: 0.9),
            border: null,
            previousPageTitle: 'Home',
            trailing: unread > 0
                ? CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _markAllRead,
                    child: Text(
                      'Read All',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : null,
          ),

          CupertinoSliverRefreshControl(onRefresh: _refresh),

          if (_notifications.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.bell_slash,
                        size: 48,
                        color: isDark
                            ? AppColors.grey600
                            : AppColors.grey400),
                    const SizedBox(height: 12),
                    Text(
                      'No notifications',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.iosLabelPrimaryDark
                            : AppColors.iosLabelPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "You're all caught up!",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.iosLabelSecondaryDark
                            : AppColors.iosLabelSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),

                  // Unread section
                  if (unread > 0) ...[
                    IOSSectionHeader('New', isDark: isDark),
                    IOSGroupedCard(
                      isDark: isDark,
                      children: [
                        for (int i = 0; i < _notifications.length; i++)
                          if (!_notifications[i].isRead) ...[
                            if (i > 0 &&
                                !_notifications
                                    .take(i)
                                    .every((n) => n.isRead))
                              IOSInsetDivider(isDark: isDark),
                            _buildTile(_notifications[i], i, isDark),
                          ],
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Read section
                  IOSSectionHeader('Earlier', isDark: isDark),
                  IOSGroupedCard(
                    isDark: isDark,
                    children: [
                      for (int i = 0; i < _notifications.length; i++)
                        if (_notifications[i].isRead) ...[
                          if (i > 0 &&
                              _notifications.take(i).any((n) => n.isRead))
                            IOSInsetDivider(isDark: isDark),
                          _buildTile(_notifications[i], i, isDark),
                        ],
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTile(NotificationModel n, int index, bool isDark) {
    final isUnread = !n.isRead;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => _markRead(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                _iconData(n.type),
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight:
                          isUnread ? FontWeight.w600 : FontWeight.w400,
                      color: isDark
                          ? AppColors.iosLabelPrimaryDark
                          : AppColors.iosLabelPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    n.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.createdAt.timeAgo,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.iosLabelTertiaryDark
                          : AppColors.iosLabelTertiary,
                    ),
                  ),
                ],
              ),
            ),

            // Unread dot
            if (isUnread)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconData(String type) => switch (type) {
        'workout_reminder' => CupertinoIcons.flame_fill,
        'water_reminder' => CupertinoIcons.drop_fill,
        'streak_warning' => CupertinoIcons.bolt_fill,
        'progress_summary' => CupertinoIcons.chart_bar_fill,
        'achievement' => CupertinoIcons.rosette,
        _ => CupertinoIcons.bell_fill,
      };

  // Mock data
  static List<NotificationModel> _mockNotifications() {
    final now = DateTime.now();
    return [
      NotificationModel(
        id: '1',
        userId: 'demo_user',
        title: 'Workout Reminder',
        body:
            "Don't forget your daily workout! You're on a 5-day streak – keep it going!",
        type: 'workout_reminder',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      NotificationModel(
        id: '2',
        userId: 'demo_user',
        title: 'Stay Hydrated 💧',
        body:
            "You've had 4 of 8 glasses today. Time for another glass of water!",
        type: 'water_reminder',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      NotificationModel(
        id: '3',
        userId: 'demo_user',
        title: 'New Achievement!',
        body:
            'Congratulations! You earned the "Week Warrior" badge for completing 7 workouts.',
        type: 'achievement',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      NotificationModel(
        id: '4',
        userId: 'demo_user',
        title: 'Weekly Progress Summary',
        body:
            'Great week! You completed 5 workouts and burned 2,340 calories.',
        type: 'progress_summary',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: '5',
        userId: 'demo_user',
        title: 'Streak Warning ⚡',
        body:
            "You haven't logged a workout today. Complete one to keep your 5-day streak alive!",
        type: 'streak_warning',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      NotificationModel(
        id: '6',
        userId: 'demo_user',
        title: 'Morning Workout Ready',
        body:
            'Your scheduled "Full Body HIIT" workout is ready. Tap to start!',
        type: 'workout_reminder',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      NotificationModel(
        id: '7',
        userId: 'demo_user',
        title: 'Monthly Progress Report',
        body:
            'Your March report is available. Check out your progress trends.',
        type: 'progress_summary',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }
}
