import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitpro/models/exercise_model.dart';
import 'package:fitpro/services/api/wger_api_service.dart';
import 'package:fitpro/repositories/workout_repository.dart';

// ─── Service singleton ─────────────────────────────────────────────────────
final wgerApiServiceProvider = Provider((ref) => WgerApiService());

// ─── All API exercises ─────────────────────────────────────────────────────
final apiExercisesProvider = FutureProvider<List<ExerciseModel>>((ref) async {
  final apiService = ref.read(wgerApiServiceProvider);
  return apiService.fetchExercises(limit: 80);
});

// ─── API exercises filtered by muscle group label ──────────────────────────
final apiExercisesByGroupProvider =
    FutureProvider.family<List<ExerciseModel>, String>((ref, group) async {
  final apiService = ref.read(wgerApiServiceProvider);
  if (group == 'All') {
    return apiService.fetchExercises(limit: 80);
  }
  return apiService.fetchByMuscleGroup(group, limit: 40);
});

// ─── Merged pool: API exercises + local DB exercises ───────────────────────
final mergedExercisesProvider = FutureProvider<List<ExerciseModel>>((ref) async {
  final List<ExerciseModel> merged = [];

  // 1. Try API exercises
  try {
    final apiExercises = await ref.watch(apiExercisesProvider.future);
    merged.addAll(apiExercises);
  } catch (_) {
    // API unavailable — continue with local
  }

  // 2. Add local DB exercises (avoid duplicates by name)
  try {
    final repo = ref.read(workoutRepositoryProvider);
    final localExercises = await repo.getAllExercises();
    final existingNames = merged.map((e) => e.name.toLowerCase()).toSet();
    for (final ex in localExercises) {
      if (!existingNames.contains(ex.name.toLowerCase())) {
        merged.add(ex);
        existingNames.add(ex.name.toLowerCase());
      }
    }
  } catch (_) {}

  return merged;
});
