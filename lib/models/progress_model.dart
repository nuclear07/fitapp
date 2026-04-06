/// Model for tracking user progress over time.
class ProgressModel {
  final String id;
  final String userId;
  final DateTime date;
  final double? weight;
  final double? bodyFatPercentage;
  final Map<String, double>? measurements; // chest, waist, hips, arms, thighs
  final String? photoUrl;
  final double? caloriesBurned;
  final int? stepsCount;
  final int? workoutsCompleted;
  final double? waterIntakeMl;

  const ProgressModel({
    required this.id,
    required this.userId,
    required this.date,
    this.weight,
    this.bodyFatPercentage,
    this.measurements,
    this.photoUrl,
    this.caloriesBurned,
    this.stepsCount,
    this.workoutsCompleted,
    this.waterIntakeMl,
  });

  factory ProgressModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(map['date'] ?? DateTime.now().toIso8601String());
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ProgressModel(
      id: id,
      userId: map['userId'] ?? '',
      date: parsedDate,
      weight: (map['weight'] as num?)?.toDouble(),
      bodyFatPercentage: (map['bodyFatPercentage'] as num?)?.toDouble(),
      measurements: map['measurements'] != null
          ? Map<String, double>.from(
              (map['measurements'] as Map).map((k, v) => MapEntry(k, (v as num).toDouble())))
          : null,
      photoUrl: map['photoUrl'],
      caloriesBurned: (map['caloriesBurned'] as num?)?.toDouble(),
      stepsCount: map['stepsCount'],
      workoutsCompleted: map['workoutsCompleted'],
      waterIntakeMl: (map['waterIntakeMl'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date.toIso8601String(),
      'weight': weight,
      'bodyFatPercentage': bodyFatPercentage,
      'measurements': measurements,
      'photoUrl': photoUrl,
      'caloriesBurned': caloriesBurned,
      'stepsCount': stepsCount,
      'workoutsCompleted': workoutsCompleted,
      'waterIntakeMl': waterIntakeMl,
    };
  }

  ProgressModel copyWith({
    double? weight,
    double? bodyFatPercentage,
    Map<String, double>? measurements,
    String? photoUrl,
    double? caloriesBurned,
    int? stepsCount,
    int? workoutsCompleted,
    double? waterIntakeMl,
  }) {
    return ProgressModel(
      id: id,
      userId: userId,
      date: date,
      weight: weight ?? this.weight,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      measurements: measurements ?? this.measurements,
      photoUrl: photoUrl ?? this.photoUrl,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      stepsCount: stepsCount ?? this.stepsCount,
      workoutsCompleted: workoutsCompleted ?? this.workoutsCompleted,
      waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
    );
  }
}
