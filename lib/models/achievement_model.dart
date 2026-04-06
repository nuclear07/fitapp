/// Model for gamification achievements/badges.
class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final String category; // workout, nutrition, streak, progress
  final int requirement; // e.g., 7 workouts, 30-day streak
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.category,
    required this.requirement,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  factory AchievementModel.fromMap(Map<String, dynamic> map, String id) {
    return AchievementModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      iconName: map['iconName'] ?? 'star',
      category: map['category'] ?? '',
      requirement: map['requirement'] ?? 1,
      isUnlocked: map['isUnlocked'] ?? false,
      unlockedAt: map['unlockedAt'] != null ? DateTime.parse(map['unlockedAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'iconName': iconName,
      'category': category,
      'requirement': requirement,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  /// Predefined achievements for the gamification system.
  static List<AchievementModel> get defaultAchievements => [
        const AchievementModel(
          id: 'first_workout',
          title: 'First Steps',
          description: 'Complete your first workout',
          iconName: 'fitness_center',
          category: 'workout',
          requirement: 1,
        ),
        const AchievementModel(
          id: 'workout_7',
          title: 'Week Warrior',
          description: 'Complete 7 workouts',
          iconName: 'local_fire_department',
          category: 'workout',
          requirement: 7,
        ),
        const AchievementModel(
          id: 'workout_30',
          title: 'Monthly Master',
          description: 'Complete 30 workouts',
          iconName: 'emoji_events',
          category: 'workout',
          requirement: 30,
        ),
        const AchievementModel(
          id: 'workout_100',
          title: 'Century Club',
          description: 'Complete 100 workouts',
          iconName: 'military_tech',
          category: 'workout',
          requirement: 100,
        ),
        const AchievementModel(
          id: 'streak_7',
          title: '7-Day Streak',
          description: 'Maintain a 7-day workout streak',
          iconName: 'whatshot',
          category: 'streak',
          requirement: 7,
        ),
        const AchievementModel(
          id: 'streak_30',
          title: '30-Day Streak',
          description: 'Maintain a 30-day workout streak',
          iconName: 'bolt',
          category: 'streak',
          requirement: 30,
        ),
        const AchievementModel(
          id: 'calories_10k',
          title: 'Calorie Crusher',
          description: 'Burn 10,000 calories total',
          iconName: 'local_fire_department',
          category: 'progress',
          requirement: 10000,
        ),
        const AchievementModel(
          id: 'hydration_hero',
          title: 'Hydration Hero',
          description: 'Hit water goal 7 days in a row',
          iconName: 'water_drop',
          category: 'nutrition',
          requirement: 7,
        ),
      ];
}
