import 'package:flutter_test/flutter_test.dart';
import 'package:fitpro/models/user_model.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/models/workout_model.dart';
import 'package:fitpro/models/food_model.dart';
import 'package:fitpro/models/meal_model.dart';
import 'package:fitpro/models/progress_model.dart';
import 'package:fitpro/models/achievement_model.dart';

void main() {
  // ═══════════════════════════════════════════════════════════════════════
  // UserModel
  // ═══════════════════════════════════════════════════════════════════════
  group('UserModel', () {
    final sampleMap = {
      'name': 'Ved Patel',
      'email': 'ved@example.com',
      'profileImage': 'https://example.com/avatar.png',
      'age': 22,
      'gender': 'Male',
      'height': 175.0,
      'weight': 70.0,
      'fitnessGoal': 'Build Muscle',
      'activityLevel': 'Moderately Active',
      'createdAt': '2026-01-01T00:00:00.000',
      'updatedAt': '2026-03-01T00:00:00.000',
      'isPremium': true,
      'streakCount': 5,
      'achievements': ['first_workout', 'streak_7'],
    };

    test('fromMap creates model correctly', () {
      final user = UserModel.fromMap(sampleMap, 'uid_123');

      expect(user.id, 'uid_123');
      expect(user.name, 'Ved Patel');
      expect(user.email, 'ved@example.com');
      expect(user.profileImage, 'https://example.com/avatar.png');
      expect(user.age, 22);
      expect(user.gender, 'Male');
      expect(user.height, 175.0);
      expect(user.weight, 70.0);
      expect(user.fitnessGoal, 'Build Muscle');
      expect(user.activityLevel, 'Moderately Active');
      expect(user.isPremium, true);
      expect(user.streakCount, 5);
      expect(user.achievements, ['first_workout', 'streak_7']);
    });

    test('fromMap handles missing optional fields', () {
      final user = UserModel.fromMap({
        'name': 'Test',
        'email': 'test@test.com',
        'createdAt': '2026-01-01T00:00:00.000',
      }, 'uid_456');

      expect(user.id, 'uid_456');
      expect(user.profileImage, isNull);
      expect(user.age, isNull);
      expect(user.gender, isNull);
      expect(user.height, isNull);
      expect(user.weight, isNull);
      expect(user.isPremium, false);
      expect(user.streakCount, 0);
      expect(user.achievements, isEmpty);
    });

    test('toMap produces correct map', () {
      final user = UserModel.fromMap(sampleMap, 'uid_123');
      final map = user.toMap();

      expect(map['name'], 'Ved Patel');
      expect(map['email'], 'ved@example.com');
      expect(map['profileImage'], 'https://example.com/avatar.png');
      expect(map['age'], 22);
      expect(map['gender'], 'Male');
      expect(map['height'], 175.0);
      expect(map['weight'], 70.0);
      expect(map['fitnessGoal'], 'Build Muscle');
      expect(map['activityLevel'], 'Moderately Active');
      expect(map['isPremium'], true);
      expect(map['streakCount'], 5);
      expect(map['achievements'], ['first_workout', 'streak_7']);
      expect(map['createdAt'], '2026-01-01T00:00:00.000');
      expect(map['updatedAt'], '2026-03-01T00:00:00.000');
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = UserModel.fromMap(sampleMap, 'uid_123');
      final roundTripped = UserModel.fromMap(original.toMap(), 'uid_123');

      expect(roundTripped.name, original.name);
      expect(roundTripped.email, original.email);
      expect(roundTripped.age, original.age);
      expect(roundTripped.weight, original.weight);
      expect(roundTripped.isPremium, original.isPremium);
      expect(roundTripped.achievements, original.achievements);
    });

    test('copyWith overrides specified fields', () {
      final user = UserModel.fromMap(sampleMap, 'uid_123');
      final updated = user.copyWith(
        name: 'New Name',
        weight: 75.0,
        isPremium: false,
      );

      expect(updated.id, 'uid_123'); // id unchanged
      expect(updated.name, 'New Name');
      expect(updated.weight, 75.0);
      expect(updated.isPremium, false);
      expect(updated.email, 'ved@example.com'); // unchanged
      expect(updated.age, 22); // unchanged
    });

    test('copyWith with no arguments returns identical values', () {
      final user = UserModel.fromMap(sampleMap, 'uid_123');
      final copy = user.copyWith();

      expect(copy.name, user.name);
      expect(copy.email, user.email);
      expect(copy.weight, user.weight);
      expect(copy.isPremium, user.isPremium);
    });

    test('empty() returns empty user', () {
      final user = UserModel.empty();

      expect(user.id, '');
      expect(user.name, '');
      expect(user.email, '');
      expect(user.isPremium, false);
      expect(user.streakCount, 0);
      expect(user.achievements, isEmpty);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // ExerciseModel
  // ═══════════════════════════════════════════════════════════════════════
  group('ExerciseModel', () {
    final sampleMap = {
      'name': 'Push-ups',
      'description': 'Classic push-up exercise',
      'duration': 60,
      'reps': 15,
      'sets': 3,
      'calories': 50.0,
      'videoUrl': 'https://example.com/video.mp4',
      'muscleGroup': 'Chest',
      'difficulty': 'Intermediate',
      'imageUrl': 'https://example.com/pushup.png',
      'metValue': 8.0,
    };

    test('fromMap creates model correctly', () {
      final exercise = ExerciseModel.fromMap(sampleMap, 'ex_1');

      expect(exercise.id, 'ex_1');
      expect(exercise.name, 'Push-ups');
      expect(exercise.description, 'Classic push-up exercise');
      expect(exercise.duration, 60);
      expect(exercise.reps, 15);
      expect(exercise.sets, 3);
      expect(exercise.calories, 50.0);
      expect(exercise.videoUrl, 'https://example.com/video.mp4');
      expect(exercise.muscleGroup, 'Chest');
      expect(exercise.difficulty, 'Intermediate');
      expect(exercise.imageUrl, 'https://example.com/pushup.png');
      expect(exercise.metValue, 8.0);
    });

    test('fromMap provides defaults for missing fields', () {
      final exercise = ExerciseModel.fromMap({}, 'ex_2');

      expect(exercise.name, '');
      expect(exercise.description, '');
      expect(exercise.duration, 30);
      expect(exercise.reps, isNull);
      expect(exercise.sets, isNull);
      expect(exercise.calories, 0.0);
      expect(exercise.muscleGroup, '');
      expect(exercise.difficulty, 'Beginner');
      expect(exercise.metValue, 5.0);
    });

    test('toMap produces correct map', () {
      final exercise = ExerciseModel.fromMap(sampleMap, 'ex_1');
      final map = exercise.toMap();

      expect(map['name'], 'Push-ups');
      expect(map['description'], 'Classic push-up exercise');
      expect(map['duration'], 60);
      expect(map['reps'], 15);
      expect(map['sets'], 3);
      expect(map['calories'], 50.0);
      expect(map['muscleGroup'], 'Chest');
      expect(map['difficulty'], 'Intermediate');
      expect(map['metValue'], 8.0);
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = ExerciseModel.fromMap(sampleMap, 'ex_1');
      final roundTripped = ExerciseModel.fromMap(original.toMap(), 'ex_1');

      expect(roundTripped.name, original.name);
      expect(roundTripped.calories, original.calories);
      expect(roundTripped.muscleGroup, original.muscleGroup);
      expect(roundTripped.metValue, original.metValue);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // WorkoutModel
  // ═══════════════════════════════════════════════════════════════════════
  group('WorkoutModel', () {
    final sampleMap = {
      'name': 'Morning HIIT',
      'description': 'High intensity interval training',
      'category': 'HIIT',
      'difficulty': 'Advanced',
      'durationMinutes': 45,
      'estimatedCalories': 400.0,
      'exercises': [
        {
          'name': 'Burpees',
          'description': 'Full body exercise',
          'duration': 30,
          'calories': 10.0,
          'muscleGroup': 'Full Body',
          'difficulty': 'Advanced',
          'metValue': 8.0,
        },
        {
          'name': 'Mountain Climbers',
          'description': 'Core exercise',
          'duration': 30,
          'calories': 8.0,
          'muscleGroup': 'Core',
          'difficulty': 'Intermediate',
          'metValue': 6.0,
        },
      ],
      'imageUrl': 'https://example.com/hiit.png',
      'isPremium': true,
      'createdBy': 'system',
      'createdAt': '2026-01-15T10:00:00.000',
    };

    test('fromMap creates model correctly', () {
      final workout = WorkoutModel.fromMap(sampleMap, 'w_1');

      expect(workout.id, 'w_1');
      expect(workout.name, 'Morning HIIT');
      expect(workout.description, 'High intensity interval training');
      expect(workout.category, 'HIIT');
      expect(workout.difficulty, 'Advanced');
      expect(workout.durationMinutes, 45);
      expect(workout.estimatedCalories, 400.0);
      expect(workout.exercises.length, 2);
      expect(workout.exercises[0].name, 'Burpees');
      expect(workout.exercises[1].name, 'Mountain Climbers');
      expect(workout.isPremium, true);
      expect(workout.createdBy, 'system');
    });

    test('fromMap provides defaults for missing fields', () {
      final workout = WorkoutModel.fromMap({}, 'w_2');

      expect(workout.name, '');
      expect(workout.category, 'Strength');
      expect(workout.difficulty, 'Beginner');
      expect(workout.durationMinutes, 30);
      expect(workout.estimatedCalories, 0.0);
      expect(workout.exercises, isEmpty);
      expect(workout.isPremium, false);
      expect(workout.createdBy, 'system');
    });

    test('toMap produces correct map', () {
      final workout = WorkoutModel.fromMap(sampleMap, 'w_1');
      final map = workout.toMap();

      expect(map['name'], 'Morning HIIT');
      expect(map['category'], 'HIIT');
      expect(map['difficulty'], 'Advanced');
      expect(map['durationMinutes'], 45);
      expect(map['estimatedCalories'], 400.0);
      expect(map['isPremium'], true);
      expect((map['exercises'] as List).length, 2);
      expect(map['createdAt'], '2026-01-15T10:00:00.000');
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = WorkoutModel.fromMap(sampleMap, 'w_1');
      final roundTripped = WorkoutModel.fromMap(original.toMap(), 'w_1');

      expect(roundTripped.name, original.name);
      expect(roundTripped.category, original.category);
      expect(roundTripped.estimatedCalories, original.estimatedCalories);
      expect(roundTripped.exercises.length, original.exercises.length);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // FoodModel
  // ═══════════════════════════════════════════════════════════════════════
  group('FoodModel', () {
    final sampleMap = {
      'name': 'Chicken Breast',
      'calories': 165.0,
      'protein': 31.0,
      'carbs': 0.0,
      'fats': 3.6,
      'servingSize': '100g',
      'barcode': '1234567890',
      'imageUrl': 'https://example.com/chicken.png',
    };

    test('fromMap creates model correctly', () {
      final food = FoodModel.fromMap(sampleMap, 'f_1');

      expect(food.id, 'f_1');
      expect(food.name, 'Chicken Breast');
      expect(food.calories, 165.0);
      expect(food.protein, 31.0);
      expect(food.carbs, 0.0);
      expect(food.fats, 3.6);
      expect(food.servingSize, '100g');
      expect(food.barcode, '1234567890');
    });

    test('fromMap provides defaults for missing fields', () {
      final food = FoodModel.fromMap({}, 'f_2');

      expect(food.name, '');
      expect(food.calories, 0.0);
      expect(food.protein, 0.0);
      expect(food.carbs, 0.0);
      expect(food.fats, 0.0);
      expect(food.servingSize, '1 serving');
      expect(food.barcode, isNull);
    });

    test('toMap produces correct map', () {
      final food = FoodModel.fromMap(sampleMap, 'f_1');
      final map = food.toMap();

      expect(map['name'], 'Chicken Breast');
      expect(map['calories'], 165.0);
      expect(map['protein'], 31.0);
      expect(map['carbs'], 0.0);
      expect(map['fats'], 3.6);
      expect(map['servingSize'], '100g');
      expect(map['barcode'], '1234567890');
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = FoodModel.fromMap(sampleMap, 'f_1');
      final roundTripped = FoodModel.fromMap(original.toMap(), 'f_1');

      expect(roundTripped.name, original.name);
      expect(roundTripped.calories, original.calories);
      expect(roundTripped.protein, original.protein);
      expect(roundTripped.fats, original.fats);
    });

    test('macroCalories returns correct value', () {
      final food = FoodModel.fromMap(sampleMap, 'f_1');

      // protein*4 + carbs*4 + fats*9
      // 31*4 + 0*4 + 3.6*9 = 124 + 0 + 32.4 = 156.4
      expect(food.macroCalories, closeTo(156.4, 0.01));
    });

    test('macroCalories is zero when all macros are zero', () {
      final food = FoodModel.fromMap({}, 'f_3');
      expect(food.macroCalories, 0.0);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // MealModel
  // ═══════════════════════════════════════════════════════════════════════
  group('MealModel', () {
    final sampleMap = {
      'userId': 'user_1',
      'category': 'Lunch',
      'food': {
        'name': 'Grilled Salmon',
        'calories': 250.0,
        'protein': 30.0,
        'carbs': 0.0,
        'fats': 14.0,
        'servingSize': '150g',
      },
      'foodId': 'food_1',
      'servings': 2.0,
      'loggedAt': '2026-03-04T12:30:00.000',
    };

    test('fromMap creates model correctly', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');

      expect(meal.id, 'm_1');
      expect(meal.userId, 'user_1');
      expect(meal.category, 'Lunch');
      expect(meal.food.name, 'Grilled Salmon');
      expect(meal.servings, 2.0);
    });

    test('fromMap provides defaults for missing fields', () {
      final meal = MealModel.fromMap({
        'food': {'name': 'Apple'},
        'foodId': 'f_x',
      }, 'm_2');

      expect(meal.userId, '');
      expect(meal.category, 'Snacks');
      expect(meal.servings, 1.0);
    });

    test('toMap produces correct map', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');
      final map = meal.toMap();

      expect(map['userId'], 'user_1');
      expect(map['category'], 'Lunch');
      expect(map['servings'], 2.0);
      expect(map['foodId'], 'food_1');
      expect(map['loggedAt'], '2026-03-04T12:30:00.000');
      expect((map['food'] as Map)['name'], 'Grilled Salmon');
    });

    test('totalCalories multiplies by servings', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');
      // 250 * 2 = 500
      expect(meal.totalCalories, 500.0);
    });

    test('totalProtein multiplies by servings', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');
      // 30 * 2 = 60
      expect(meal.totalProtein, 60.0);
    });

    test('totalCarbs multiplies by servings', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');
      // 0 * 2 = 0
      expect(meal.totalCarbs, 0.0);
    });

    test('totalFats multiplies by servings', () {
      final meal = MealModel.fromMap(sampleMap, 'm_1');
      // 14 * 2 = 28
      expect(meal.totalFats, 28.0);
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = MealModel.fromMap(sampleMap, 'm_1');
      final roundTripped = MealModel.fromMap(original.toMap(), 'm_1');

      expect(roundTripped.userId, original.userId);
      expect(roundTripped.category, original.category);
      expect(roundTripped.servings, original.servings);
      expect(roundTripped.food.name, original.food.name);
      expect(roundTripped.totalCalories, original.totalCalories);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // ProgressModel
  // ═══════════════════════════════════════════════════════════════════════
  group('ProgressModel', () {
    final sampleMap = {
      'userId': 'user_1',
      'date': '2026-03-04T00:00:00.000',
      'weight': 72.5,
      'bodyFatPercentage': 18.0,
      'measurements': {
        'chest': 100.0,
        'waist': 80.0,
        'hips': 95.0,
      },
      'photoUrl': 'https://example.com/progress.png',
      'caloriesBurned': 350.0,
      'stepsCount': 8500,
      'workoutsCompleted': 1,
      'waterIntakeMl': 2500.0,
    };

    test('fromMap creates model correctly', () {
      final progress = ProgressModel.fromMap(sampleMap, 'p_1');

      expect(progress.id, 'p_1');
      expect(progress.userId, 'user_1');
      expect(progress.weight, 72.5);
      expect(progress.bodyFatPercentage, 18.0);
      expect(progress.measurements!['chest'], 100.0);
      expect(progress.measurements!['waist'], 80.0);
      expect(progress.measurements!['hips'], 95.0);
      expect(progress.photoUrl, 'https://example.com/progress.png');
      expect(progress.caloriesBurned, 350.0);
      expect(progress.stepsCount, 8500);
      expect(progress.workoutsCompleted, 1);
      expect(progress.waterIntakeMl, 2500.0);
    });

    test('fromMap handles missing optional fields', () {
      final progress = ProgressModel.fromMap({
        'userId': 'user_2',
        'date': '2026-03-04T00:00:00.000',
      }, 'p_2');

      expect(progress.userId, 'user_2');
      expect(progress.weight, isNull);
      expect(progress.bodyFatPercentage, isNull);
      expect(progress.measurements, isNull);
      expect(progress.photoUrl, isNull);
      expect(progress.caloriesBurned, isNull);
      expect(progress.stepsCount, isNull);
      expect(progress.workoutsCompleted, isNull);
      expect(progress.waterIntakeMl, isNull);
    });

    test('toMap produces correct map', () {
      final progress = ProgressModel.fromMap(sampleMap, 'p_1');
      final map = progress.toMap();

      expect(map['userId'], 'user_1');
      expect(map['date'], '2026-03-04T00:00:00.000');
      expect(map['weight'], 72.5);
      expect(map['bodyFatPercentage'], 18.0);
      expect((map['measurements'] as Map)['chest'], 100.0);
      expect(map['caloriesBurned'], 350.0);
      expect(map['stepsCount'], 8500);
      expect(map['workoutsCompleted'], 1);
      expect(map['waterIntakeMl'], 2500.0);
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = ProgressModel.fromMap(sampleMap, 'p_1');
      final roundTripped = ProgressModel.fromMap(original.toMap(), 'p_1');

      expect(roundTripped.userId, original.userId);
      expect(roundTripped.weight, original.weight);
      expect(roundTripped.bodyFatPercentage, original.bodyFatPercentage);
      expect(roundTripped.caloriesBurned, original.caloriesBurned);
      expect(roundTripped.stepsCount, original.stepsCount);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // AchievementModel
  // ═══════════════════════════════════════════════════════════════════════
  group('AchievementModel', () {
    final sampleMap = {
      'title': 'First Steps',
      'description': 'Complete your first workout',
      'iconName': 'fitness_center',
      'category': 'workout',
      'requirement': 1,
      'isUnlocked': true,
      'unlockedAt': '2026-02-15T14:30:00.000',
    };

    test('fromMap creates model correctly', () {
      final achievement = AchievementModel.fromMap(sampleMap, 'a_1');

      expect(achievement.id, 'a_1');
      expect(achievement.title, 'First Steps');
      expect(achievement.description, 'Complete your first workout');
      expect(achievement.iconName, 'fitness_center');
      expect(achievement.category, 'workout');
      expect(achievement.requirement, 1);
      expect(achievement.isUnlocked, true);
      expect(achievement.unlockedAt, isNotNull);
    });

    test('fromMap provides defaults for missing fields', () {
      final achievement = AchievementModel.fromMap({}, 'a_2');

      expect(achievement.title, '');
      expect(achievement.description, '');
      expect(achievement.iconName, 'star');
      expect(achievement.category, '');
      expect(achievement.requirement, 1);
      expect(achievement.isUnlocked, false);
      expect(achievement.unlockedAt, isNull);
    });

    test('toMap produces correct map', () {
      final achievement = AchievementModel.fromMap(sampleMap, 'a_1');
      final map = achievement.toMap();

      expect(map['title'], 'First Steps');
      expect(map['description'], 'Complete your first workout');
      expect(map['iconName'], 'fitness_center');
      expect(map['category'], 'workout');
      expect(map['requirement'], 1);
      expect(map['isUnlocked'], true);
      expect(map['unlockedAt'], '2026-02-15T14:30:00.000');
    });

    test('toMap with null unlockedAt', () {
      final achievement = AchievementModel.fromMap({
        'title': 'Locked',
        'isUnlocked': false,
      }, 'a_3');
      final map = achievement.toMap();

      expect(map['isUnlocked'], false);
      expect(map['unlockedAt'], isNull);
    });

    test('toMap → fromMap round-trip preserves data', () {
      final original = AchievementModel.fromMap(sampleMap, 'a_1');
      final roundTripped = AchievementModel.fromMap(original.toMap(), 'a_1');

      expect(roundTripped.title, original.title);
      expect(roundTripped.category, original.category);
      expect(roundTripped.requirement, original.requirement);
      expect(roundTripped.isUnlocked, original.isUnlocked);
    });

    test('defaultAchievements returns a non-empty list', () {
      final defaults = AchievementModel.defaultAchievements;
      expect(defaults, isNotEmpty);
      expect(defaults.length, 8);
    });

    test('defaultAchievements contains expected achievement ids', () {
      final defaults = AchievementModel.defaultAchievements;
      final ids = defaults.map((a) => a.id).toList();

      expect(ids, contains('first_workout'));
      expect(ids, contains('workout_7'));
      expect(ids, contains('workout_30'));
      expect(ids, contains('workout_100'));
      expect(ids, contains('streak_7'));
      expect(ids, contains('streak_30'));
      expect(ids, contains('calories_10k'));
      expect(ids, contains('hydration_hero'));
    });

    test('defaultAchievements are all initially locked', () {
      final defaults = AchievementModel.defaultAchievements;
      for (final a in defaults) {
        expect(a.isUnlocked, false);
        expect(a.unlockedAt, isNull);
      }
    });

    test('defaultAchievements cover expected categories', () {
      final defaults = AchievementModel.defaultAchievements;
      final categories = defaults.map((a) => a.category).toSet();

      expect(categories, containsAll(['workout', 'streak', 'progress', 'nutrition']));
    });
  });
}
