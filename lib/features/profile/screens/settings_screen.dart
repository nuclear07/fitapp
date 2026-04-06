import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/providers/nutrition_provider.dart';

/// Settings detail screen with notification preferences, unit options,
/// and app info.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _workoutReminder = true;
  bool _waterReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);

  // Unit prefs (mock)
  String _weightUnit = 'kg';
  String _heightUnit = 'cm';

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _clearCache() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cache cleared!', style: GoogleFonts.poppins()),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _editGoalDialog(
      String title, String suffix, double current, Function(double) onSave) async {
    final controller = TextEditingController(text: current.toInt().toString());
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            suffixText: suffix,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text('Save', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
    if (result != null && double.tryParse(result) != null) {
      onSave(double.parse(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final dailyNutrition = ref.watch(dailyNutritionProvider);
    final waterIntake = ref.watch(waterIntakeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
        children: [
          // ─── Notification Preferences ───────────────────
          _sectionHeader('Notification Preferences', isDark),
          SwitchListTile(
            title: Text('Workout Reminder',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text(
              'Daily reminder to complete your workout',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey500),
            ),
            value: _workoutReminder,
            onChanged: (v) => setState(() => _workoutReminder = v),
            activeThumbColor: AppColors.primary,
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.fitness_center_rounded,
                  color: AppColors.primary, size: 20),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          SwitchListTile(
            title: Text('Water Reminder',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text(
              'Hourly reminder to drink water',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey500),
            ),
            value: _waterReminder,
            onChanged: (v) => setState(() => _waterReminder = v),
            activeThumbColor: AppColors.primary,
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.water_drop_rounded,
                  color: AppColors.info, size: 20),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          // ─── Reminder time ──────────────────────────────
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.access_time_rounded,
                  color: AppColors.warning, size: 20),
            ),
            title: Text('Reminder Time',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            trailing: Text(
              _reminderTime.format(context),
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
            onTap: _pickTime,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const Divider(height: 32),

          // ─── Daily Goals ───────────────────────────────
          _sectionHeader('Daily Goals', isDark),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.local_fire_department_rounded,
                  color: AppColors.error, size: 20),
            ),
            title: Text('Calorie Goal',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('${dailyNutrition.calorieGoal.toInt()} kcal',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey500)),
            trailing: Icon(Icons.edit_rounded, color: AppColors.grey400, size: 18),
            onTap: () => _editGoalDialog(
                'Calorie Goal', 'kcal', dailyNutrition.calorieGoal, (v) {
              ref.read(dailyNutritionProvider.notifier).updateCalorieGoal(v);
            }),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.water_drop_rounded,
                  color: AppColors.info, size: 20),
            ),
            title: Text('Water Goal',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('${waterIntake.goalMl.toInt()} mL',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey500)),
            trailing: Icon(Icons.edit_rounded, color: AppColors.grey400, size: 18),
            onTap: () => _editGoalDialog(
                'Water Goal', 'mL', waterIntake.goalMl, (v) {
              ref.read(waterIntakeProvider.notifier).updateWaterGoal(v);
            }),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const Divider(height: 32),

          // ─── Unit Preferences ───────────────────────────
          _sectionHeader('Unit Preferences', isDark),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.monitor_weight_outlined,
                  color: AppColors.accent, size: 20),
            ),
            title: Text('Weight Unit',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'kg', label: Text('kg')),
                ButtonSegment(value: 'lbs', label: Text('lbs')),
              ],
              selected: {_weightUnit},
              onSelectionChanged: (s) =>
                  setState(() => _weightUnit = s.first),
              style: ButtonStyle(
                textStyle: WidgetStatePropertyAll(
                    GoogleFonts.poppins(fontSize: 12)),
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.height_rounded,
                  color: AppColors.success, size: 20),
            ),
            title: Text('Height Unit',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'cm', label: Text('cm')),
                ButtonSegment(value: 'ft', label: Text('ft')),
              ],
              selected: {_heightUnit},
              onSelectionChanged: (s) =>
                  setState(() => _heightUnit = s.first),
              style: ButtonStyle(
                textStyle: WidgetStatePropertyAll(
                    GoogleFonts.poppins(fontSize: 12)),
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const Divider(height: 32),

          // ─── Storage ────────────────────────────────────
          _sectionHeader('Storage', isDark),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delete_sweep_rounded,
                  color: AppColors.error, size: 20),
            ),
            title: Text('Clear Cache',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('Remove locally cached data',
                style:
                    GoogleFonts.poppins(fontSize: 12, color: AppColors.grey500)),
            onTap: _clearCache,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const Divider(height: 32),

          // ─── App info ───────────────────────────────────
          _sectionHeader('App Info', isDark),
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.info_outline_rounded,
                  color: AppColors.primary, size: 20),
            ),
            title: Text('App Version',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            trailing: Text(
              'v${AppConstants.appVersion}',
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.grey500),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark
              ? AppColors.iosLabelSecondaryDark
              : AppColors.iosLabelSecondary,
        ),
      ),
    );
  }
}
