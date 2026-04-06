/// User model representing a FitPro user profile.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final int? age;
  final String? gender;
  final double? height; // in cm
  final double? weight; // in kg
  final String? fitnessGoal;
  final String? activityLevel;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isPremium;
  final int streakCount;
  final List<String> achievements;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.age,
    this.gender,
    this.height,
    this.weight,
    this.fitnessGoal,
    this.activityLevel,
    required this.createdAt,
    this.updatedAt,
    this.isPremium = false,
    this.streakCount = 0,
    this.achievements = const [],
  });

  /// Create from Postgres document.
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedCreatedAt;
    try {
      parsedCreatedAt = DateTime.parse(map['created_at'] ?? map['createdAt'] ?? DateTime.now().toIso8601String());
    } catch (_) {
      parsedCreatedAt = DateTime.now();
    }

    DateTime? parsedUpdatedAt;
    try {
      if (map['updated_at'] != null) {
        parsedUpdatedAt = DateTime.parse(map['updated_at']);
      } else if (map['updatedAt'] != null) {
        parsedUpdatedAt = DateTime.parse(map['updatedAt']);
      }
    } catch (_) {
      parsedUpdatedAt = null;
    }

    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profile_image'] ?? map['profileImage'],
      age: map['age'],
      gender: map['gender'],
      height: (map['height'] as num?)?.toDouble(),
      weight: (map['weight'] as num?)?.toDouble(),
      fitnessGoal: map['fitness_goal'] ?? map['fitnessGoal'],
      activityLevel: map['activity_level'] ?? map['activityLevel'],
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      isPremium: map['is_premium'] ?? map['isPremium'] ?? false,
      streakCount: map['streak_count'] ?? map['streakCount'] ?? 0,
      achievements: List<String>.from(map['achievements'] ?? []),
    );
  }

  /// Convert to Postgres-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profile_image': profileImage,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'fitness_goal': fitnessGoal,
      'activity_level': activityLevel,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_premium': isPremium,
      'streak_count': streakCount,
      'achievements': achievements,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? profileImage,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? fitnessGoal,
    String? activityLevel,
    DateTime? updatedAt,
    bool? isPremium,
    int? streakCount,
    List<String>? achievements,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      activityLevel: activityLevel ?? this.activityLevel,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPremium: isPremium ?? this.isPremium,
      streakCount: streakCount ?? this.streakCount,
      achievements: achievements ?? this.achievements,
    );
  }

  /// Empty user for initial state.
  static UserModel empty() => UserModel(
        id: '',
        name: '',
        email: '',
        createdAt: DateTime.now(),
      );
}
