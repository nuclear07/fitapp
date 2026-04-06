import 'exercise_model.dart';

/// Model representing a complete workout plan.
class WorkoutModel {
  final String id;
  final String name;
  final String description;
  final String category; // Strength, Cardio, HIIT, Yoga, Stretching
  final String difficulty;
  final int durationMinutes;
  final double estimatedCalories;
  final List<ExerciseModel> exercises;
  final String? imageUrl;
  final bool isPremium;
  final String createdBy; // userId or 'system'
  final DateTime createdAt;

  const WorkoutModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.exercises,
    this.imageUrl,
    this.isPremium = false,
    this.createdBy = 'system',
    required this.createdAt,
  });

  factory WorkoutModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedCreatedAt;
    try {
      parsedCreatedAt = DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String());
    } catch (_) {
      parsedCreatedAt = DateTime.now();
    }

    return WorkoutModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'Strength',
      difficulty: map['difficulty'] ?? 'Beginner',
      durationMinutes: map['durationMinutes'] ?? 30,
      estimatedCalories: (map['estimatedCalories'] as num?)?.toDouble() ?? 0,
      exercises: (map['exercises'] as List<dynamic>?)
              ?.asMap()
              .entries
              .map((e) => ExerciseModel.fromMap(e.value as Map<String, dynamic>, e.key.toString()))
              .toList() ??
          [],
      imageUrl: map['imageUrl'],
      isPremium: map['isPremium'] ?? false,
      createdBy: map['createdBy'] ?? 'system',
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'durationMinutes': durationMinutes,
      'estimatedCalories': estimatedCalories,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'imageUrl': imageUrl,
      'isPremium': isPremium,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  WorkoutModel copyWith({
    String? name,
    String? description,
    String? category,
    String? difficulty,
    int? durationMinutes,
    double? estimatedCalories,
    List<ExerciseModel>? exercises,
    String? imageUrl,
    bool? isPremium,
  }) {
    return WorkoutModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      exercises: exercises ?? this.exercises,
      imageUrl: imageUrl ?? this.imageUrl,
      isPremium: isPremium ?? this.isPremium,
      createdBy: createdBy,
      createdAt: createdAt,
    );
  }
}

/// Represents a completed workout session.
class WorkoutSession {
  final String id;
  final String workoutId;
  final String workoutName;
  final String userId;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationSeconds;
  final double caloriesBurned;
  final List<String> completedExerciseIds;

  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.userId,
    required this.startedAt,
    required this.completedAt,
    required this.durationSeconds,
    required this.caloriesBurned,
    required this.completedExerciseIds,
  });

  factory WorkoutSession.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedStartedAt;
    DateTime parsedCompletedAt;
    try {
      parsedStartedAt = DateTime.parse(map['startedAt']);
    } catch (_) {
      parsedStartedAt = DateTime.now();
    }
    try {
      parsedCompletedAt = DateTime.parse(map['completedAt']);
    } catch (_) {
      parsedCompletedAt = DateTime.now();
    }

    return WorkoutSession(
      id: id,
      workoutId: map['workoutId'] ?? '',
      workoutName: map['workoutName'] ?? 'Workout',
      userId: map['userId'] ?? '',
      startedAt: parsedStartedAt,
      completedAt: parsedCompletedAt,
      durationSeconds: map['durationSeconds'] ?? 0,
      caloriesBurned: (map['caloriesBurned'] as num?)?.toDouble() ?? 0,
      completedExerciseIds: List<String>.from(map['completedExerciseIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'workoutId': workoutId,
      'workoutName': workoutName,
      'userId': userId,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'caloriesBurned': caloriesBurned,
      'completedExerciseIds': completedExerciseIds,
    };
  }
}
