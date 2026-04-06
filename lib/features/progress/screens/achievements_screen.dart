import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/widgets/empty_state_widget.dart';
import 'package:fitpro/models/achievement_model.dart';
import 'package:fitpro/providers/progress_provider.dart';
import 'package:fitpro/features/progress/widgets/achievement_badge.dart';

/// Grid screen listing all achievement badges with category filtering.
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  String _selectedCategory = 'all';

  static const _categories = [
    'all',
    'workout',
    'streak',
    'nutrition',
    'progress',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(achievementProvider.notifier).loadAchievements(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(achievementProvider);
    final filtered = _filtered(state.all);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Achievements',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: state.isLoading && state.all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ─── Unlocked counter ───────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          color: AppColors.warning, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        '${state.unlocked.length} of ${state.all.length} Unlocked',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.iosLabelPrimaryDark
                              : AppColors.iosLabelPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Category filters ───────────────────────
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final selected = _selectedCategory == cat;
                      return FilterChip(
                        label: Text(
                          _categoryLabel(cat),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.white
                                : (isDark
                                    ? AppColors.iosLabelSecondaryDark
                                    : AppColors.iosLabelSecondary),
                          ),
                        ),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark
                            ? AppColors.iosGroupedBackgroundSecondaryDark
                            : AppColors.iosFillTertiary,
                        checkmarkColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // ─── Grid ───────────────────────────────────
                Expanded(
                  child: filtered.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.emoji_events_outlined,
                          title: 'No achievements yet',
                          subtitle:
                              'Keep working out to unlock badges!',
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final a = filtered[i];
                            return AchievementBadge(
                              achievement: a,
                              progress: a.isUnlocked ? 1.0 : 0.35,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  List<AchievementModel> _filtered(List<AchievementModel> all) {
    if (_selectedCategory == 'all') return all;
    return all.where((a) => a.category == _selectedCategory).toList();
  }

  String _categoryLabel(String cat) => switch (cat) {
        'all' => 'All',
        'workout' => 'Workout',
        'streak' => 'Streak',
        'nutrition' => 'Nutrition',
        'progress' => 'Progress',
        _ => cat,
      };
}
