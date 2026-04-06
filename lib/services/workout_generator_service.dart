import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/models/workout_model.dart';

class WorkoutGeneratorService {
  final _uuid = const Uuid();
  final _random = Random();

  /// Generates a randomized workout from a pool of exercises.
  WorkoutModel generateDailyWorkout({
    required String targetMuscleGroup,
    required List<ExerciseModel> availableExercises,
    int numExercises = 5,
  }) {
    // Filter by muscle group if not 'Random'
    List<ExerciseModel> pool = availableExercises;
    if (targetMuscleGroup.toLowerCase() != 'random') {
      pool = availableExercises.where((e) {
        return e.muscleGroup.toLowerCase() == targetMuscleGroup.toLowerCase();
      }).toList();
    }

    // If still empty (no matching exercises), fallback to all
    if (pool.isEmpty) {
      pool = List.from(availableExercises);
    }

    // Shuffle and pick
    pool.shuffle(_random);
    final selected = pool.take(numExercises).toList();

    // Calculate metadata
    int totalDurationSecs = 0;
    double totalCalories = 0.0;
    for (var ex in selected) {
      // rough duration calculation: (duration * reps * sets) or just a fixed value if it's dynamic
      final sets = ex.sets ?? 3;
      final exDuration = ex.duration;
      totalDurationSecs += (exDuration * sets);
      totalCalories += (ex.calories * sets);
    }

    final durationMinutes = (totalDurationSecs / 60).round();

    return WorkoutModel(
      id: _uuid.v4(),
      name: 'Daily ${targetMuscleGroup != 'Random' ? targetMuscleGroup : 'Mix'} Workout',
      description: 'A randomly generated workout focusing on $targetMuscleGroup.',
      category: targetMuscleGroup != 'Random' ? 'Targeted' : 'Full Body',
      difficulty: 'Intermediate',
      durationMinutes: durationMinutes > 0 ? durationMinutes : 15,
      estimatedCalories: totalCalories > 0 ? totalCalories : 150.0,
      exercises: selected,
      createdAt: DateTime.now(),
      createdBy: 'system', // 'system' or userId if tied to a user directly
    );
  }
}
