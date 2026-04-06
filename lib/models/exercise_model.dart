/// Model representing a single exercise.
class ExerciseModel {
  final String id;
  final String name;
  final String description;
  final int duration; // in seconds
  final int? reps;
  final int? sets;
  final double calories;
  final String? videoUrl;
  final String muscleGroup;
  final String difficulty; // Beginner, Intermediate, Advanced, Expert
  final String? imageUrl;
  final double metValue; // Metabolic Equivalent of Task

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    this.reps,
    this.sets,
    required this.calories,
    this.videoUrl,
    required this.muscleGroup,
    required this.difficulty,
    this.imageUrl,
    this.metValue = 5.0,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map, String id) {
    return ExerciseModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      duration: map['duration'] ?? 30,
      reps: map['reps'],
      sets: map['sets'],
      calories: (map['calories'] as num?)?.toDouble() ?? 0,
      videoUrl: map['videoUrl'],
      muscleGroup: map['muscleGroup'] ?? '',
      difficulty: map['difficulty'] ?? 'Beginner',
      imageUrl: map['imageUrl'],
      metValue: (map['metValue'] as num?)?.toDouble() ?? 5.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'duration': duration,
      'reps': reps,
      'sets': sets,
      'calories': calories,
      'videoUrl': videoUrl,
      'muscleGroup': muscleGroup,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
      'metValue': metValue,
    };
  }

  ExerciseModel copyWith({
    String? name,
    String? description,
    int? duration,
    int? reps,
    int? sets,
    double? calories,
    String? videoUrl,
    String? muscleGroup,
    String? difficulty,
    String? imageUrl,
    double? metValue,
  }) {
    return ExerciseModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      reps: reps ?? this.reps,
      sets: sets ?? this.sets,
      calories: calories ?? this.calories,
      videoUrl: videoUrl ?? this.videoUrl,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? this.imageUrl,
      metValue: metValue ?? this.metValue,
    );
  }
}
