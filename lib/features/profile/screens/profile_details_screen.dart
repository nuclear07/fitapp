import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/providers/user_provider.dart';

class ProfileDetailsScreen extends ConsumerWidget {
  const ProfileDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final userState = ref.watch(userProfileProvider);
    final user = userState.user;

    return Scaffold(
      backgroundColor: isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
      appBar: AppBar(
        title: Text(
          'My Details',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
          ),
        ),
        backgroundColor: isDark ? AppColors.iosGroupedBackgroundDark : AppColors.iosGroupedBackground,
        elevation: 0,
        centerTitle: true,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back, color: AppColors.primary),
        ),
      ),
      body: user == null
          ? const Center(child: CupertinoActivityIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              children: [
                _buildInfoCard(
                  title: 'Personal Info',
                  isDark: isDark,
                  children: [
                    _DetailRow('Name', user.name, isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Email', user.email, isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Age', user.age?.toString() ?? '-', isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Gender', user.gender ?? '-', isDark),
                  ],
                ),
                const SizedBox(height: 24),
                _buildInfoCard(
                  title: 'Body Metrics',
                  isDark: isDark,
                  children: [
                    _DetailRow('Height', user.height != null ? '${user.height} cm' : '-', isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Weight', user.weight != null ? '${user.weight} kg' : '-', isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('BMI', userState.bmi != null ? userState.bmi!.toStringAsFixed(1) : '-', isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Status', userState.bmiCategory ?? '-', isDark),
                  ],
                ),
                const SizedBox(height: 24),
                _buildInfoCard(
                  title: 'Fitness Profile',
                  isDark: isDark,
                  children: [
                    _DetailRow('Goal', user.fitnessGoal ?? '-', isDark),
                    _Divider(isDark: isDark),
                    _DetailRow('Activity Level', user.activityLevel ?? '-', isDark),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildInfoCard({required String title, required bool isDark, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.grey500 : AppColors.grey600,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _DetailRow(this.label, this.value, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: isDark ? AppColors.iosLabelPrimaryDark : AppColors.iosLabelPrimary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.grey400 : AppColors.grey600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Divider(
        height: 1,
        thickness: 0.5,
        color: isDark ? AppColors.grey700 : AppColors.grey200,
      ),
    );
  }
}
