import 'package:flutter_test/flutter_test.dart';
import 'package:fitpro/core/utils/helpers.dart';

void main() {
  group('Helpers', () {
    // ─── BMI Calculation ───────────────────────────────────────────────
    group('calculateBMI', () {
      test('returns correct BMI for normal weight (70kg, 175cm)', () {
        final bmi = Helpers.calculateBMI(70, 175);
        // BMI = 70 / (1.75 * 1.75) ≈ 22.86
        expect(bmi, closeTo(22.86, 0.01));
      });

      test('returns correct BMI for overweight (90kg, 170cm)', () {
        final bmi = Helpers.calculateBMI(90, 170);
        // BMI = 90 / (1.70 * 1.70) ≈ 31.14
        expect(bmi, closeTo(31.14, 0.01));
      });

      test('returns correct BMI for underweight (45kg, 170cm)', () {
        final bmi = Helpers.calculateBMI(45, 170);
        // BMI = 45 / (1.70 * 1.70) ≈ 15.57
        expect(bmi, closeTo(15.57, 0.01));
      });

      test('handles edge case of very tall person', () {
        final bmi = Helpers.calculateBMI(80, 200);
        // BMI = 80 / (2.0 * 2.0) = 20.0
        expect(bmi, closeTo(20.0, 0.01));
      });
    });

    // ─── BMI Category ──────────────────────────────────────────────────
    group('getBMICategory', () {
      test('returns Underweight for BMI < 18.5', () {
        expect(Helpers.getBMICategory(16.0), 'Underweight');
        expect(Helpers.getBMICategory(18.4), 'Underweight');
      });

      test('returns Normal for BMI 18.5–24.9', () {
        expect(Helpers.getBMICategory(18.5), 'Normal');
        expect(Helpers.getBMICategory(22.0), 'Normal');
        expect(Helpers.getBMICategory(24.9), 'Normal');
      });

      test('returns Overweight for BMI 25–29.9', () {
        expect(Helpers.getBMICategory(25.0), 'Overweight');
        expect(Helpers.getBMICategory(27.5), 'Overweight');
        expect(Helpers.getBMICategory(29.9), 'Overweight');
      });

      test('returns Obese for BMI >= 30', () {
        expect(Helpers.getBMICategory(30.0), 'Obese');
        expect(Helpers.getBMICategory(40.0), 'Obese');
      });
    });

    // ─── Daily Calorie Calculation ─────────────────────────────────────
    group('calculateDailyCalories', () {
      test('calculates correctly for male with moderate activity', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 75,
          heightCm: 175,
          age: 25,
          gender: 'Male',
          activityLevel: 'Moderately Active',
        );
        // BMR = (10*75) + (6.25*175) - (5*25) + 5 = 750 + 1093.75 - 125 + 5 = 1723.75
        // Calories = 1723.75 * 1.55 = 2671.8125
        expect(calories, closeTo(2671.81, 0.1));
      });

      test('calculates correctly for female with moderate activity', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 60,
          heightCm: 165,
          age: 30,
          gender: 'Female',
          activityLevel: 'Moderately Active',
        );
        // BMR = (10*60) + (6.25*165) - (5*30) - 161 = 600 + 1031.25 - 150 - 161 = 1320.25
        // Calories = 1320.25 * 1.55 = 2046.3875
        expect(calories, closeTo(2046.39, 0.1));
      });

      test('applies Sedentary multiplier (1.2)', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 70,
          heightCm: 170,
          age: 25,
          gender: 'Male',
          activityLevel: 'Sedentary',
        );
        // BMR = (10*70) + (6.25*170) - (5*25) + 5 = 700 + 1062.5 - 125 + 5 = 1642.5
        // Calories = 1642.5 * 1.2 = 1971.0
        expect(calories, closeTo(1971.0, 0.1));
      });

      test('applies Very Active multiplier (1.725)', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 80,
          heightCm: 180,
          age: 28,
          gender: 'Male',
          activityLevel: 'Very Active',
        );
        // BMR = (10*80) + (6.25*180) - (5*28) + 5 = 800 + 1125 - 140 + 5 = 1790
        // Calories = 1790 * 1.725 = 3087.75
        expect(calories, closeTo(3087.75, 0.1));
      });

      test('applies Super Active multiplier (1.9)', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 80,
          heightCm: 180,
          age: 28,
          gender: 'Male',
          activityLevel: 'Super Active',
        );
        // BMR = 1790, Calories = 1790 * 1.9 = 3401.0
        expect(calories, closeTo(3401.0, 0.1));
      });

      test('falls back to 1.55 multiplier for unknown activity level', () {
        final calories = Helpers.calculateDailyCalories(
          weightKg: 70,
          heightCm: 170,
          age: 25,
          gender: 'Male',
          activityLevel: 'Unknown',
        );
        // BMR = 1642.5, Calories = 1642.5 * 1.55 = 2545.875
        expect(calories, closeTo(2545.88, 0.1));
      });
    });

    // ─── Macro Calculation ─────────────────────────────────────────────
    group('calculateMacros', () {
      test('returns correct macro split for 2000 calories', () {
        final macros = Helpers.calculateMacros(2000);
        // protein: (2000 * 0.30) / 4 = 150g
        // carbs:   (2000 * 0.45) / 4 = 225g
        // fat:     (2000 * 0.25) / 9 ≈ 55.56g
        expect(macros['protein'], closeTo(150.0, 0.01));
        expect(macros['carbs'], closeTo(225.0, 0.01));
        expect(macros['fat'], closeTo(55.56, 0.01));
      });

      test('returns zeros for 0 calories', () {
        final macros = Helpers.calculateMacros(0);
        expect(macros['protein'], 0.0);
        expect(macros['carbs'], 0.0);
        expect(macros['fat'], 0.0);
      });

      test('returns correct macros for 3000 calories', () {
        final macros = Helpers.calculateMacros(3000);
        // protein: (3000 * 0.30) / 4 = 225g
        // carbs:   (3000 * 0.45) / 4 = 337.5g
        // fat:     (3000 * 0.25) / 9 ≈ 83.33g
        expect(macros['protein'], closeTo(225.0, 0.01));
        expect(macros['carbs'], closeTo(337.5, 0.01));
        expect(macros['fat'], closeTo(83.33, 0.01));
      });
    });

    // ─── Timer Formatting ──────────────────────────────────────────────
    group('formatTimer', () {
      test('formats 0 seconds as 00:00', () {
        expect(Helpers.formatTimer(0), '00:00');
      });

      test('formats 65 seconds as 01:05', () {
        expect(Helpers.formatTimer(65), '01:05');
      });

      test('formats 3600 seconds as 60:00', () {
        expect(Helpers.formatTimer(3600), '60:00');
      });

      test('formats 90 seconds as 01:30', () {
        expect(Helpers.formatTimer(90), '01:30');
      });

      test('formats 5 seconds as 00:05', () {
        expect(Helpers.formatTimer(5), '00:05');
      });

      test('pads single-digit minutes and seconds', () {
        expect(Helpers.formatTimer(61), '01:01');
      });
    });

    // ─── Streak Calculation ────────────────────────────────────────────
    group('calculateStreak', () {
      test('returns 0 for empty list', () {
        expect(Helpers.calculateStreak([]), 0);
      });

      test('returns 1 for single date', () {
        expect(Helpers.calculateStreak([DateTime(2026, 3, 4)]), 1);
      });

      test('returns correct streak for consecutive days', () {
        final dates = [
          DateTime(2026, 3, 1),
          DateTime(2026, 3, 2),
          DateTime(2026, 3, 3),
          DateTime(2026, 3, 4),
        ];
        expect(Helpers.calculateStreak(dates), 4);
      });

      test('stops streak when there is a gap', () {
        final dates = [
          DateTime(2026, 3, 1),
          DateTime(2026, 3, 2),
          // gap on March 3
          DateTime(2026, 3, 4),
        ];
        expect(Helpers.calculateStreak(dates), 1);
      });

      test('handles unordered dates', () {
        final dates = [
          DateTime(2026, 3, 3),
          DateTime(2026, 3, 1),
          DateTime(2026, 3, 4),
          DateTime(2026, 3, 2),
        ];
        expect(Helpers.calculateStreak(dates), 4);
      });

      test('returns 2 for two consecutive days followed by a gap', () {
        final dates = [
          DateTime(2026, 2, 25),
          DateTime(2026, 3, 3),
          DateTime(2026, 3, 4),
        ];
        expect(Helpers.calculateStreak(dates), 2);
      });
    });

    // ─── Water Goal Calculation ────────────────────────────────────────
    group('calculateWaterGoal', () {
      test('returns 2450 ml for 70kg person', () {
        // 70 * 35 = 2450
        expect(Helpers.calculateWaterGoal(70), 2450.0);
      });

      test('returns 1750 ml for 50kg person', () {
        expect(Helpers.calculateWaterGoal(50), 1750.0);
      });

      test('returns 3500 ml for 100kg person', () {
        expect(Helpers.calculateWaterGoal(100), 3500.0);
      });

      test('returns 0 ml for 0kg', () {
        expect(Helpers.calculateWaterGoal(0), 0.0);
      });
    });
  });
}
