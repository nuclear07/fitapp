
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/helpers.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:go_router/go_router.dart';
import 'package:fitpro/routing/route_names.dart';
import 'package:fitpro/providers/auth_provider.dart';

/// Greeting card – flat iOS style (parent provides the card container).
class GreetingCard extends ConsumerWidget {
  const GreetingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final greeting = Helpers.getGreeting();
    final today = DateTime.now().formattedFull;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.go('/profile'),
      child: Row(
      children: [
        // Avatar
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: user?.profileImage != null && user!.profileImage!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    user.profileImage!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _defaultAvatar(user.name, isDark),
                  ),
                )
              : _defaultAvatar(user?.name ?? 'U', isDark),
        ),
        const SizedBox(width: 14),

        // Text content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting 👋',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
              ),
              Text(
                user?.name ?? 'Fitness Enthusiast',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                today,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
    );
  }

  Widget _defaultAvatar(String name, bool isDark) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Center(
      child: Text(
        initial,
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
