import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/exercise_model.dart';
import '../../models/workout_model.dart';
import '../../models/food_model.dart';
import '../../models/meal_model.dart';
import '../../models/progress_model.dart';
import '../../models/user_model.dart';
import '../../models/achievement_model.dart';
import '../../models/notification_model.dart';

/// Provides rich, deterministic sample data for demo / offline mode.
///
/// All IDs are stable so that cross-references (e.g. workout exercises,
/// meal food items) remain consistent between app restarts.
class MockDataService {
  // =========================================================================
  // EXERCISES  (12 items across 6 muscle groups)
  // =========================================================================

  static List<ExerciseModel> get exercises => [
        const ExerciseModel(
          id: 'ex_001',
          name: 'Push-Ups',
          description:
              'Classic bodyweight exercise targeting chest, shoulders, and triceps. Keep your core tight and lower until your chest nearly touches the floor.',
          duration: 60,
          reps: 15,
          sets: 3,
          calories: 8.0,
          muscleGroup: 'Chest',
          difficulty: 'Beginner',
          metValue: 3.8,
          imageUrl: 'https://images.unsplash.com/photo-1598971639058-bb4579c8c7d7?w=400',
        ),
        const ExerciseModel(
          id: 'ex_002',
          name: 'Barbell Bench Press',
          description:
              'Compound movement for building chest mass. Lie flat on a bench, grip the bar slightly wider than shoulder-width, lower to mid-chest, and press up.',
          duration: 90,
          reps: 10,
          sets: 4,
          calories: 12.0,
          muscleGroup: 'Chest',
          difficulty: 'Intermediate',
          metValue: 6.0,
          imageUrl: 'https://images.unsplash.com/photo-1534368786749-b63e05c90863?w=400',
        ),
        const ExerciseModel(
          id: 'ex_003',
          name: 'Pull-Ups',
          description:
              'Upper-body compound exercise targeting lats, biceps, and rear delts. Hang from a bar with an overhand grip and pull up until your chin clears the bar.',
          duration: 60,
          reps: 8,
          sets: 3,
          calories: 10.0,
          muscleGroup: 'Back',
          difficulty: 'Intermediate',
          metValue: 8.0,
          imageUrl: 'https://images.unsplash.com/photo-1598971457999-ca4ef48a9a71?w=400',
        ),
        const ExerciseModel(
          id: 'ex_004',
          name: 'Deadlift',
          description:
              'Full-body compound lift emphasizing the posterior chain. Stand with feet hip-width apart, hinge at the hips, and lift the barbell by extending hips and knees.',
          duration: 120,
          reps: 6,
          sets: 4,
          calories: 15.0,
          muscleGroup: 'Back',
          difficulty: 'Advanced',
          metValue: 8.0,
          imageUrl: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400',
        ),
        const ExerciseModel(
          id: 'ex_005',
          name: 'Barbell Squat',
          description:
              'King of leg exercises. Place the bar on your upper traps, squat down until thighs are parallel, then drive through your heels to stand.',
          duration: 120,
          reps: 8,
          sets: 4,
          calories: 14.0,
          muscleGroup: 'Legs',
          difficulty: 'Intermediate',
          metValue: 7.5,
          imageUrl: 'https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400',
        ),
        const ExerciseModel(
          id: 'ex_006',
          name: 'Lunges',
          description:
              'Unilateral leg exercise for quads, hamstrings, and glutes. Step forward, lower your back knee toward the floor, and push back to start.',
          duration: 60,
          reps: 12,
          sets: 3,
          calories: 9.0,
          muscleGroup: 'Legs',
          difficulty: 'Beginner',
          metValue: 5.0,
          imageUrl: 'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?w=400',
        ),
        const ExerciseModel(
          id: 'ex_007',
          name: 'Overhead Press',
          description:
              'Shoulder compound movement. Press the barbell from shoulder height to full lockout overhead while keeping your core braced.',
          duration: 90,
          reps: 8,
          sets: 4,
          calories: 10.0,
          muscleGroup: 'Shoulders',
          difficulty: 'Intermediate',
          metValue: 6.0,
          imageUrl: 'https://images.unsplash.com/photo-1532029837206-abbe2b7620e3?w=400',
        ),
        const ExerciseModel(
          id: 'ex_008',
          name: 'Plank',
          description:
              'Isometric core exercise. Hold a push-up position with arms straight or on forearms, keeping your body in a straight line from head to heels.',
          duration: 60,
          reps: null,
          sets: 3,
          calories: 5.0,
          muscleGroup: 'Core',
          difficulty: 'Beginner',
          metValue: 4.0,
          imageUrl: 'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?w=400',
        ),
        const ExerciseModel(
          id: 'ex_009',
          name: 'Russian Twists',
          description:
              'Seated rotational core exercise. Lean back slightly, lift your feet off the ground, and twist side to side holding a weight or medicine ball.',
          duration: 45,
          reps: 20,
          sets: 3,
          calories: 7.0,
          muscleGroup: 'Core',
          difficulty: 'Beginner',
          metValue: 4.5,
          imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        ),
        const ExerciseModel(
          id: 'ex_010',
          name: 'Burpees',
          description:
              'Full-body cardio exercise. From standing, drop into a push-up, perform a push-up, jump your feet forward, and explosively jump up with arms overhead.',
          duration: 45,
          reps: 10,
          sets: 3,
          calories: 12.0,
          muscleGroup: 'Full Body',
          difficulty: 'Advanced',
          metValue: 9.0,
          imageUrl: 'https://images.unsplash.com/photo-1601422407692-ec4eeec1d9b3?w=400',
        ),
        const ExerciseModel(
          id: 'ex_011',
          name: 'Jump Rope',
          description:
              'High-intensity cardio. Keep elbows close to your body, use wrist flicks to spin the rope, and jump just high enough to clear it.',
          duration: 300,
          reps: null,
          sets: 1,
          calories: 15.0,
          muscleGroup: 'Cardio',
          difficulty: 'Beginner',
          metValue: 11.0,
          imageUrl: 'https://images.unsplash.com/photo-1515775538093-d2d95c5e4c1a?w=400',
        ),
        const ExerciseModel(
          id: 'ex_012',
          name: 'Mountain Climbers',
          description:
              'Dynamic core and cardio exercise. In a push-up position, alternate driving knees toward your chest at a fast pace.',
          duration: 45,
          reps: 20,
          sets: 3,
          calories: 10.0,
          muscleGroup: 'Full Body',
          difficulty: 'Intermediate',
          metValue: 8.0,
          imageUrl: 'https://images.unsplash.com/photo-1599058917765-a780eda07a3e?w=400',
        ),
        // --- NEW EXTENDED EXERCISES ---
        const ExerciseModel(
          id: 'ex_013',
          name: 'Bicep Curls',
          description: 'Isolation exercise for biceps. Keep elbows tucked in and curl the weight up.',
          duration: 60, reps: 12, sets: 3, calories: 6.0, muscleGroup: 'Arms', difficulty: 'Beginner', metValue: 3.5,
          imageUrl: 'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400',
        ),
        const ExerciseModel(
          id: 'ex_014',
          name: 'Tricep Dips',
          description: 'Bodyweight exercise for triceps. Lower your body until elbows are at 90 degrees.',
          duration: 60, reps: 15, sets: 3, calories: 7.0, muscleGroup: 'Arms', difficulty: 'Intermediate', metValue: 5.0,
          imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400',
        ),
        const ExerciseModel(
          id: 'ex_015',
          name: 'Leg Press',
          description: 'Machine compound lift for quads, hamstrings, and glutes. Push the platform away using your heels.',
          duration: 90, reps: 10, sets: 4, calories: 12.0, muscleGroup: 'Legs', difficulty: 'Intermediate', metValue: 6.0,
          imageUrl: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400',
        ),
        const ExerciseModel(
          id: 'ex_016',
          name: 'Calf Raises',
          description: 'Isolation for calves. Stand on an edge, lower your heels, then press up onto your toes.',
          duration: 60, reps: 20, sets: 4, calories: 5.0, muscleGroup: 'Legs', difficulty: 'Beginner', metValue: 3.0,
          imageUrl: 'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?w=400',
        ),
        const ExerciseModel(
          id: 'ex_017',
          name: 'Romanian Deadlift (RDL)',
          description: 'Hamstring and glute focus. Hinge at the hips keeping a slight bend in knees, lower the bar, thrust forward.',
          duration: 90, reps: 8, sets: 4, calories: 10.0, muscleGroup: 'Legs', difficulty: 'Advanced', metValue: 6.0,
          imageUrl: 'https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400',
        ),
        const ExerciseModel(
          id: 'ex_018',
          name: 'Dumbbell Flyes',
          description: 'Chest isolation. Lie on bench with dumbbells, slightly bend elbows, open arms wide, squeeze chest to close.',
          duration: 60, reps: 12, sets: 3, calories: 8.0, muscleGroup: 'Chest', difficulty: 'Intermediate', metValue: 4.5,
          imageUrl: 'https://images.unsplash.com/photo-1534368786749-b63e05c90863?w=400',
        ),
        const ExerciseModel(
          id: 'ex_019',
          name: 'Lateral Raises',
          description: 'Shoulder isolation (lateral head). Lift dumbbells to the sides until shoulder height.',
          duration: 60, reps: 15, sets: 4, calories: 6.0, muscleGroup: 'Shoulders', difficulty: 'Intermediate', metValue: 4.0,
          imageUrl: 'https://images.unsplash.com/photo-1532029837206-abbe2b7620e3?w=400',
        ),
        const ExerciseModel(
          id: 'ex_020',
          name: 'Lat Pulldown',
          description: 'Cable back exercise. Pull the bar down to your collarbone, squeezing your lats.',
          duration: 60, reps: 10, sets: 4, calories: 9.0, muscleGroup: 'Back', difficulty: 'Beginner', metValue: 5.0,
          imageUrl: 'https://images.unsplash.com/photo-1598971457999-ca4ef48a9a71?w=400',
        ),
        const ExerciseModel(
          id: 'ex_021',
          name: 'Seated Cable Row',
          description: 'Mid-back thickness. Sit at cable machine, pull attachment to your lower stomach keeping back straight.',
          duration: 60, reps: 12, sets: 3, calories: 8.0, muscleGroup: 'Back', difficulty: 'Intermediate', metValue: 4.5,
          imageUrl: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400',
        ),
        const ExerciseModel(
          id: 'ex_022',
          name: 'Bicycle Crunches',
          description: 'Core exercise for obliques. Alternate bringing opposite elbow to opposite knee.',
          duration: 45, reps: 30, sets: 3, calories: 8.0, muscleGroup: 'Core', difficulty: 'Beginner', metValue: 5.0,
          imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        ),
        const ExerciseModel(
          id: 'ex_023',
          name: 'Leg Raises',
          description: 'Lower abs. Lie flat, keeping legs straight, raise them to 90 degrees, lower slowly.',
          duration: 60, reps: 15, sets: 3, calories: 6.0, muscleGroup: 'Core', difficulty: 'Intermediate', metValue: 4.0,
          imageUrl: 'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?w=400',
        ),
        const ExerciseModel(
          id: 'ex_024',
          name: 'Box Jumps',
          description: 'Plyometric leg power. Explosively jump onto a sturdy box, step down carefully.',
          duration: 60, reps: 8, sets: 3, calories: 12.0, muscleGroup: 'Legs', difficulty: 'Advanced', metValue: 8.0,
          imageUrl: 'https://images.unsplash.com/photo-1601422407692-ec4eeec1d9b3?w=400',
        ),
        const ExerciseModel(
          id: 'ex_025',
          name: 'Kettlebell Swings',
          description: 'Full body power. Hinge at hips to swing kettlebell back, thrust hips to swing it parallel to floor.',
          duration: 60, reps: 15, sets: 4, calories: 15.0, muscleGroup: 'Full Body', difficulty: 'Intermediate', metValue: 8.5,
          imageUrl: 'https://images.unsplash.com/photo-1517963879433-6ad2b056d712?w=400',
        ),
        const ExerciseModel(
          id: 'ex_026',
          name: 'Yoga Sun Salutations',
          description: 'Flowing stretch. Combines forward folds, chaturanga, upward dog, downward dog for mobility.',
          duration: 300, reps: null, sets: 1, calories: 20.0, muscleGroup: 'Full Body', difficulty: 'Beginner', metValue: 3.5,
          imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=400',
        ),
        const ExerciseModel(
          id: 'ex_027',
          name: 'High Knees',
          description: 'HIIT cardio. Run in place bringing knees to chest level as fast as possible.',
          duration: 30, reps: null, sets: 4, calories: 10.0, muscleGroup: 'Cardio', difficulty: 'Intermediate', metValue: 11.0,
          imageUrl: 'https://images.unsplash.com/photo-1599058917765-a780eda07a3e?w=400',
        ),
      ];

  // =========================================================================
  // WORKOUTS  (5 items)
  // =========================================================================

  static List<WorkoutModel> get workouts => [
        WorkoutModel(
          id: 'wk_001',
          name: 'Full Body Blast',
          description:
              'A balanced full-body workout hitting all major muscle groups in under 45 minutes. Perfect for busy schedules.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 45,
          estimatedCalories: 380,
          exercises: [exercises[0], exercises[4], exercises[2], exercises[7], exercises[9]],
          createdBy: 'system',
          createdAt: DateTime(2026, 1, 15),
          imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600',
        ),
        WorkoutModel(
          id: 'wk_002',
          name: 'HIIT Cardio Burn',
          description:
              'High-intensity interval training designed to torch calories and improve cardiovascular endurance. 30 seconds on, 15 seconds off.',
          category: 'HIIT',
          difficulty: 'Advanced',
          durationMinutes: 25,
          estimatedCalories: 320,
          exercises: [exercises[9], exercises[11], exercises[10], exercises[8]],
          createdBy: 'system',
          createdAt: DateTime(2026, 1, 20),
          imageUrl: 'https://images.unsplash.com/photo-1517963879433-6ad2b056d712?w=600',
        ),
        WorkoutModel(
          id: 'wk_003',
          name: 'Upper Body Strength',
          description:
              'Build serious upper body strength with compound movements targeting chest, back, and shoulders.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 50,
          estimatedCalories: 400,
          exercises: [exercises[1], exercises[2], exercises[6], exercises[0], exercises[3]],
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 1),
          imageUrl: 'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=600',
        ),
        WorkoutModel(
          id: 'wk_004',
          name: 'Core & Abs Focus',
          description:
              'Sculpt and strengthen your midsection with this targeted core workout. No equipment needed.',
          category: 'Strength',
          difficulty: 'Beginner',
          durationMinutes: 20,
          estimatedCalories: 150,
          exercises: [exercises[7], exercises[8], exercises[11]],
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 10),
          imageUrl: 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=600',
        ),
        WorkoutModel(
          id: 'wk_005',
          name: 'Leg Day Power',
          description:
              'Heavy compound leg training for building quad, hamstring, and glute strength. Warm up thoroughly before starting.',
          category: 'Strength',
          difficulty: 'Advanced',
          durationMinutes: 55,
          estimatedCalories: 450,
          exercises: [exercises[4], exercises[5], exercises[3], exercises[9]],
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 15),
          imageUrl: 'https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=600',
        ),
        WorkoutModel(
          id: 'wk_006',
          name: 'Ultimate Arm Pump',
          description: 'A dedicated arm workout designed to build bicep peaks and tricep horseshoes.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 30,
          estimatedCalories: 250,
          exercises: [exercises[12], exercises[13], exercises[0]], // Curls, Dips, Pushups
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 16),
          imageUrl: 'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=600',
        ),
        WorkoutModel(
          id: 'wk_007',
          name: 'Yoga Morning Mobility',
          description: 'A gentle stretching and yoga routine to wake up your body and improve mobility.',
          category: 'Yoga',
          difficulty: 'Beginner',
          durationMinutes: 20,
          estimatedCalories: 100,
          exercises: [exercises[25], exercises[7]], // Yoga, Plank
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 18),
          imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=600',
        ),
        WorkoutModel(
          id: 'wk_008',
          name: 'Cardio Shred',
          description: 'Burn maximum fat with this intense cardio circuit.',
          category: 'Cardio',
          difficulty: 'Advanced',
          durationMinutes: 35,
          estimatedCalories: 450,
          exercises: [exercises[10], exercises[26], exercises[11], exercises[24]], // Jump rope, High knees, Mountain climbers, Swings
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 20),
          imageUrl: 'https://images.unsplash.com/photo-1515775538093-d2d95c5e4c1a?w=600',
        ),
        WorkoutModel(
          id: 'wk_009',
          name: 'Push Day Mastery',
          description: 'Focus heavily on the pushing muscles: Chest, Shoulders, and Triceps.',
          category: 'Strength',
          difficulty: 'Advanced',
          durationMinutes: 60,
          estimatedCalories: 450,
          exercises: [exercises[1], exercises[17], exercises[6], exercises[18], exercises[13]], // Bench, Flyes, OHP, Lateral raise, Dips
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 22),
          imageUrl: 'https://images.unsplash.com/photo-1534368786749-b63e05c90863?w=600',
        ),
        WorkoutModel(
          id: 'wk_010',
          name: 'Pull Day Domination',
          description: 'Focus heavily on the pulling muscles: Back and Biceps.',
          category: 'Strength',
          difficulty: 'Advanced',
          durationMinutes: 60,
          estimatedCalories: 420,
          exercises: [exercises[3], exercises[2], exercises[19], exercises[20], exercises[12]], // DL, Pullups, Lat pulldown, Row, Curls
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 24),
          imageUrl: 'https://images.unsplash.com/photo-1598971457999-ca4ef48a9a71?w=600',
        ),
        WorkoutModel(
          id: 'wk_011',
          name: 'Lower Body Aesthetics',
          description: 'A comprehensive leg day focusing on quads, hamstrings, and calves for aesthetic development.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 50,
          estimatedCalories: 400,
          exercises: [exercises[4], exercises[14], exercises[16], exercises[15]], // Squat, Leg press, RDL, Calf raises
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 26),
          imageUrl: 'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?w=600',
        ),
        WorkoutModel(
          id: 'wk_012',
          name: 'Ab Sculptor',
          description: 'Target all areas of your core: obliques, upper, and lower abs.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 15,
          estimatedCalories: 120,
          exercises: [exercises[8], exercises[21], exercises[22], exercises[7]], // Twists, Bicycle, Leg raises, Plank
          createdBy: 'system',
          createdAt: DateTime(2026, 2, 28),
          imageUrl: 'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?w=600',
        ),
        WorkoutModel(
          id: 'wk_013',
          name: 'Explosive Power',
          description: 'Develop fast-twitch muscle fibers with plyometrics and explosive compound movements.',
          category: 'HIIT',
          difficulty: 'Expert',
          durationMinutes: 40,
          estimatedCalories: 500,
          exercises: [exercises[23], exercises[24], exercises[9], exercises[4]], // Box jumps, Swings, Burpees, Squats
          createdBy: 'system',
          createdAt: DateTime(2026, 3, 1),
          imageUrl: 'https://images.unsplash.com/photo-1601422407692-ec4eeec1d9b3?w=600',
        ),
        WorkoutModel(
          id: 'wk_014',
          name: 'Beginner Foundation',
          description: 'A gentle introduction to strength training utilizing basic movement patterns safely.',
          category: 'Strength',
          difficulty: 'Beginner',
          durationMinutes: 30,
          estimatedCalories: 200,
          exercises: [exercises[0], exercises[5], exercises[19], exercises[7]], // Pushups, Lunges, Lat pulldown, Plank
          createdBy: 'system',
          createdAt: DateTime(2026, 3, 5),
          imageUrl: 'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?w=600',
        ),
        WorkoutModel(
          id: 'wk_015',
          name: 'Shoulder Boulder',
          description: 'A focused routine specifically targeting all three heads of the deltoids.',
          category: 'Strength',
          difficulty: 'Intermediate',
          durationMinutes: 35,
          estimatedCalories: 280,
          exercises: [exercises[6], exercises[18], exercises[0]], // OHP, lateral raises, pushups
          createdBy: 'system',
          createdAt: DateTime(2026, 3, 8),
          imageUrl: 'https://images.unsplash.com/photo-1532029837206-abbe2b7620e3?w=600',
        ),
      ];

  // =========================================================================
  // WORKOUT SESSIONS (demo history)
  // =========================================================================

  static List<WorkoutSession> get workoutSessions {
    final now = DateTime.now();
    return [
      WorkoutSession(
        id: 'ws_001',
        workoutId: 'wk_001',
        workoutName: 'Full Body Strength',
        userId: 'demo_user_001',
        startedAt: now.subtract(const Duration(days: 1, hours: 2)),
        completedAt: now.subtract(const Duration(days: 1, hours: 1, minutes: 15)),
        durationSeconds: 2700,
        caloriesBurned: 365,
        completedExerciseIds: ['ex_001', 'ex_005', 'ex_003', 'ex_008', 'ex_010'],
      ),
      WorkoutSession(
        id: 'ws_002',
        workoutId: 'wk_002',
        workoutName: 'HIIT Cardio Blast',
        userId: 'demo_user_001',
        startedAt: now.subtract(const Duration(days: 3, hours: 1)),
        completedAt: now.subtract(const Duration(days: 3, minutes: 35)),
        durationSeconds: 1500,
        caloriesBurned: 310,
        completedExerciseIds: ['ex_010', 'ex_012', 'ex_011', 'ex_009'],
      ),
      WorkoutSession(
        id: 'ws_003',
        workoutId: 'wk_003',
        workoutName: 'Upper Body Power',
        userId: 'demo_user_001',
        startedAt: now.subtract(const Duration(days: 5, hours: 3)),
        completedAt: now.subtract(const Duration(days: 5, hours: 2, minutes: 10)),
        durationSeconds: 3000,
        caloriesBurned: 390,
        completedExerciseIds: ['ex_002', 'ex_003', 'ex_007', 'ex_001', 'ex_004'],
      ),
      WorkoutSession(
        id: 'ws_004',
        workoutId: 'wk_004',
        workoutName: 'Yoga Flow',
        userId: 'demo_user_001',
        startedAt: now.subtract(const Duration(days: 6, hours: 1)),
        completedAt: now.subtract(const Duration(days: 6, minutes: 40)),
        durationSeconds: 1200,
        caloriesBurned: 140,
        completedExerciseIds: ['ex_008', 'ex_009', 'ex_012'],
      ),
      WorkoutSession(
        id: 'ws_005',
        workoutId: 'wk_005',
        workoutName: 'Core Crusher',
        userId: 'demo_user_001',
        startedAt: now.subtract(const Duration(days: 8, hours: 2)),
        completedAt: now.subtract(const Duration(days: 8, hours: 1, minutes: 5)),
        durationSeconds: 3300,
        caloriesBurned: 430,
        completedExerciseIds: ['ex_005', 'ex_006', 'ex_004', 'ex_010'],
      ),
    ];
  }

  // =========================================================================
  // FOOD ITEMS  (20 items)
  // =========================================================================

  static List<FoodModel> get foodItems => const [
        FoodModel(id: 'fd_001', name: 'Grilled Chicken Breast', calories: 165, protein: 31.0, carbs: 0.0, fats: 3.6, servingSize: '100g'),
        FoodModel(id: 'fd_002', name: 'Brown Rice', calories: 216, protein: 5.0, carbs: 45.0, fats: 1.8, servingSize: '1 cup (195g)'),
        FoodModel(id: 'fd_003', name: 'Banana', calories: 105, protein: 1.3, carbs: 27.0, fats: 0.4, servingSize: '1 medium (118g)'),
        FoodModel(id: 'fd_004', name: 'Greek Yogurt (Plain)', calories: 100, protein: 17.0, carbs: 6.0, fats: 0.7, servingSize: '170g'),
        FoodModel(id: 'fd_005', name: 'Salmon Fillet', calories: 208, protein: 20.0, carbs: 0.0, fats: 13.0, servingSize: '100g'),
        FoodModel(id: 'fd_006', name: 'Scrambled Eggs (2)', calories: 182, protein: 12.0, carbs: 2.0, fats: 14.0, servingSize: '2 large eggs'),
        FoodModel(id: 'fd_007', name: 'Oatmeal', calories: 154, protein: 5.0, carbs: 27.0, fats: 2.6, servingSize: '1 cup cooked (234g)'),
        FoodModel(id: 'fd_008', name: 'Almonds', calories: 164, protein: 6.0, carbs: 6.0, fats: 14.0, servingSize: '1 oz (28g)'),
        FoodModel(id: 'fd_009', name: 'Sweet Potato', calories: 103, protein: 2.0, carbs: 24.0, fats: 0.1, servingSize: '1 medium (130g)'),
        FoodModel(id: 'fd_010', name: 'Broccoli (Steamed)', calories: 55, protein: 3.7, carbs: 11.0, fats: 0.6, servingSize: '1 cup (156g)'),
        FoodModel(id: 'fd_011', name: 'Whey Protein Shake', calories: 120, protein: 24.0, carbs: 3.0, fats: 1.5, servingSize: '1 scoop (30g)'),
        FoodModel(id: 'fd_012', name: 'Avocado', calories: 240, protein: 3.0, carbs: 12.0, fats: 22.0, servingSize: '1 medium (150g)'),
        FoodModel(id: 'fd_013', name: 'Whole Wheat Bread', calories: 69, protein: 3.6, carbs: 12.0, fats: 1.1, servingSize: '1 slice (28g)'),
        FoodModel(id: 'fd_014', name: 'Peanut Butter', calories: 188, protein: 8.0, carbs: 6.0, fats: 16.0, servingSize: '2 tbsp (32g)'),
        FoodModel(id: 'fd_015', name: 'Apple', calories: 95, protein: 0.5, carbs: 25.0, fats: 0.3, servingSize: '1 medium (182g)'),
        FoodModel(id: 'fd_016', name: 'Cottage Cheese (Low Fat)', calories: 163, protein: 28.0, carbs: 6.0, fats: 2.3, servingSize: '1 cup (226g)'),
        FoodModel(id: 'fd_017', name: 'Quinoa', calories: 222, protein: 8.0, carbs: 39.0, fats: 3.5, servingSize: '1 cup cooked (185g)'),
        FoodModel(id: 'fd_018', name: 'Spinach Salad', calories: 23, protein: 2.9, carbs: 3.6, fats: 0.4, servingSize: '1 cup (30g)'),
        FoodModel(id: 'fd_019', name: 'Tuna (Canned, Water)', calories: 116, protein: 26.0, carbs: 0.0, fats: 0.8, servingSize: '1 can (142g)'),
        FoodModel(id: 'fd_020', name: 'Mixed Berries', calories: 70, protein: 1.0, carbs: 17.0, fats: 0.5, servingSize: '1 cup (150g)'),
      ];

  // =========================================================================
  // MEALS (demo daily log for today)
  // =========================================================================

  static List<MealModel> get todayMeals {
    final today = DateTime.now();
    return [
      MealModel(
        id: 'ml_001',
        userId: 'demo_user_001',
        category: 'Breakfast',
        food: foodItems[6], // Oatmeal
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 7, 30),
      ),
      MealModel(
        id: 'ml_002',
        userId: 'demo_user_001',
        category: 'Breakfast',
        food: foodItems[2], // Banana
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 7, 35),
      ),
      MealModel(
        id: 'ml_003',
        userId: 'demo_user_001',
        category: 'Lunch',
        food: foodItems[0], // Grilled Chicken
        servings: 1.5,
        loggedAt: DateTime(today.year, today.month, today.day, 12, 30),
      ),
      MealModel(
        id: 'ml_004',
        userId: 'demo_user_001',
        category: 'Lunch',
        food: foodItems[1], // Brown Rice
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 12, 30),
      ),
      MealModel(
        id: 'ml_005',
        userId: 'demo_user_001',
        category: 'Lunch',
        food: foodItems[9], // Broccoli
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 12, 35),
      ),
      MealModel(
        id: 'ml_006',
        userId: 'demo_user_001',
        category: 'Snacks',
        food: foodItems[10], // Whey Protein
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 15, 0),
      ),
      MealModel(
        id: 'ml_007',
        userId: 'demo_user_001',
        category: 'Snacks',
        food: foodItems[7], // Almonds
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 15, 5),
      ),
      MealModel(
        id: 'ml_008',
        userId: 'demo_user_001',
        category: 'Dinner',
        food: foodItems[4], // Salmon
        servings: 1.5,
        loggedAt: DateTime(today.year, today.month, today.day, 19, 0),
      ),
      MealModel(
        id: 'ml_009',
        userId: 'demo_user_001',
        category: 'Dinner',
        food: foodItems[8], // Sweet Potato
        servings: 1.0,
        loggedAt: DateTime(today.year, today.month, today.day, 19, 0),
      ),
    ];
  }

  /// Yesterday's meals for history demo.
  static List<MealModel> get yesterdayMeals {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return [
      MealModel(
        id: 'ml_y01',
        userId: 'demo_user_001',
        category: 'Breakfast',
        food: foodItems[5], // Scrambled Eggs
        servings: 1.0,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0),
      ),
      MealModel(
        id: 'ml_y02',
        userId: 'demo_user_001',
        category: 'Breakfast',
        food: foodItems[12], // Whole Wheat Bread
        servings: 2.0,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0),
      ),
      MealModel(
        id: 'ml_y03',
        userId: 'demo_user_001',
        category: 'Lunch',
        food: foodItems[18], // Tuna
        servings: 1.0,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 12, 15),
      ),
      MealModel(
        id: 'ml_y04',
        userId: 'demo_user_001',
        category: 'Lunch',
        food: foodItems[16], // Quinoa
        servings: 1.0,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 12, 20),
      ),
      MealModel(
        id: 'ml_y05',
        userId: 'demo_user_001',
        category: 'Dinner',
        food: foodItems[0], // Grilled Chicken
        servings: 1.0,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 19, 30),
      ),
      MealModel(
        id: 'ml_y06',
        userId: 'demo_user_001',
        category: 'Dinner',
        food: foodItems[11], // Avocado
        servings: 0.5,
        loggedAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 19, 30),
      ),
    ];
  }

  // =========================================================================
  // USER PROFILE
  // =========================================================================

  static UserModel get demoUser => UserModel(
        id: 'demo_user_001',
        name: 'Alex Johnson',
        email: 'demo@fitpro.app',
        profileImage: 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?w=200',
        age: 28,
        gender: 'Male',
        height: 178.0,
        weight: 76.5,
        fitnessGoal: 'Build Muscle',
        activityLevel: 'Moderate',
        createdAt: DateTime(2025, 6, 15),
        updatedAt: DateTime(2026, 3, 1),
        isPremium: true,
        streakCount: 12,
        achievements: ['first_workout', 'workout_7', 'streak_7'],
      );

  // =========================================================================
  // PROGRESS ENTRIES  (last 30 days)
  // =========================================================================

  static List<ProgressModel> get progressEntries {
    final now = DateTime.now();
    return List.generate(30, (i) {
      final date = now.subtract(Duration(days: 29 - i));
      // Simulate gradual weight loss and fitness improvement.
      final weight = 78.0 - (i * 0.05);
      final bodyFat = 18.0 - (i * 0.05);
      return ProgressModel(
        id: 'pg_${i.toString().padLeft(3, '0')}',
        userId: 'demo_user_001',
        date: date,
        weight: double.parse(weight.toStringAsFixed(1)),
        bodyFatPercentage: double.parse(bodyFat.toStringAsFixed(1)),
        measurements: {
          'chest': 101.0 + (i * 0.05),
          'waist': 84.0 - (i * 0.1),
          'hips': 98.0 - (i * 0.03),
          'biceps': 35.0 + (i * 0.04),
          'thighs': 58.0 + (i * 0.02),
        },
        caloriesBurned: 250.0 + (i % 5) * 50,
        stepsCount: 6000 + (i % 7) * 1000,
        workoutsCompleted: i % 2 == 0 ? 1 : 0,
        waterIntakeMl: 1800.0 + (i % 4) * 250,
      );
    });
  }

  // =========================================================================
  // DAILY NUTRITION SUMMARY
  // =========================================================================

  static DailyNutrition get todayNutrition =>
      DailyNutrition.fromMeals(DateTime.now(), todayMeals, 2000);

  static DailyNutrition get yesterdayNutrition =>
      DailyNutrition.fromMeals(
        DateTime.now().subtract(const Duration(days: 1)),
        yesterdayMeals,
        2250,
      );

  // =========================================================================
  // WATER TRACKING (demo for today, in mL)
  // =========================================================================

  static double get todayWaterIntakeMl => 2000.0;

  /// Returns a map of hour -> ml consumed for today's water log.
  static Map<int, double> get waterLog => {
        7: 250.0,
        9: 300.0,
        11: 250.0,
        13: 300.0,
        15: 250.0,
        17: 350.0,
        19: 300.0,
      };

  // =========================================================================
  // ACHIEVEMENTS
  // =========================================================================

  static List<AchievementModel> get achievements {
    final defaults = AchievementModel.defaultAchievements;
    final unlockedIds = {'first_workout', 'workout_7', 'streak_7'};
    return defaults.map((a) {
      if (unlockedIds.contains(a.id)) {
        return AchievementModel(
          id: a.id,
          title: a.title,
          description: a.description,
          iconName: a.iconName,
          category: a.category,
          requirement: a.requirement,
          isUnlocked: true,
          unlockedAt: DateTime(2026, 2, 20),
        );
      }
      return a;
    }).toList();
  }

  // =========================================================================
  // NOTIFICATIONS (demo)
  // =========================================================================

  static List<NotificationModel> get notifications {
    final now = DateTime.now();
    return [
      NotificationModel(
        id: 'nt_001',
        userId: 'demo_user_001',
        title: 'Workout Reminder',
        body: "Time to crush today's workout! Your Full Body Blast is waiting.",
        type: 'workout_reminder',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'nt_002',
        userId: 'demo_user_001',
        title: 'Stay Hydrated! 💧',
        body: "You've had 1500ml today. Drink 250ml more to stay on track.",
        type: 'water_reminder',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      NotificationModel(
        id: 'nt_003',
        userId: 'demo_user_001',
        title: '12-Day Streak! 🔥',
        body: "Amazing consistency! You're on a 12-day workout streak.",
        type: 'streak_warning',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'nt_004',
        userId: 'demo_user_001',
        title: 'Weekly Summary',
        body: 'You completed 5 workouts and burned 1,635 calories this week.',
        type: 'progress_summary',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  // =========================================================================
  // FAVORITES (demo workout IDs)
  // =========================================================================

  static List<String> get favoriteWorkoutIds => ['wk_001', 'wk_003'];

  // =========================================================================
  // HELPER: Convert models to maps (useful for seeding Firestore mock)
  // =========================================================================

  /// Returns all exercises as a Firestore-compatible seed map.
  static Map<String, Map<String, dynamic>> get exerciseSeedData =>
      {for (final e in exercises) e.id: e.toMap()};

  /// Returns all workouts as a Firestore-compatible seed map.
  static Map<String, Map<String, dynamic>> get workoutSeedData =>
      {for (final w in workouts) w.id: w.toMap()};

  /// Returns all food items as a Firestore-compatible seed map.
  static Map<String, Map<String, dynamic>> get foodSeedData =>
      {for (final f in foodItems) f.id: f.toMap()};

  /// Returns today's meals as a seed map.
  static Map<String, Map<String, dynamic>> get mealSeedData =>
      {for (final m in todayMeals) m.id: m.toMap()};

  /// Returns progress entries as a seed map.
  static Map<String, Map<String, dynamic>> get progressSeedData =>
      {for (final p in progressEntries) p.id: p.toMap()};

  /// Returns workout sessions as a seed map.
  static Map<String, Map<String, dynamic>> get sessionSeedData =>
      {for (final s in workoutSessions) s.id: s.toMap()};
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final mockDataServiceProvider = Provider<MockDataService>((ref) {
  return MockDataService();
});
