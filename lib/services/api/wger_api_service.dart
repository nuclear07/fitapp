import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fitpro/models/exercise_model.dart';
import 'package:uuid/uuid.dart';

/// Service for fetching exercises from the free wger.de REST API.
///
/// API docs: https://wger.de/api/v2/
/// No authentication required for read-only access.
class WgerApiService {
  static const String _baseUrl = 'https://wger.de/api/v2';
  final _uuid = const Uuid();

  /// In-memory cache for the session so we don't re-fetch constantly.
  List<ExerciseModel>? _cachedExercises;

  /// All categories for UI filter chips.
  static const List<String> muscleGroups = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Arms',
    'Shoulders',
    'Abs',
    'Full Body',
  ];

  /// Fetches a list of English exercises.
  /// Results are cached in memory for the session.
  /// We use the search endpoint as it reliably returns named exercises.
  Future<List<ExerciseModel>> fetchExercises({int limit = 80}) async {
    if (_cachedExercises != null) return _cachedExercises!;
    
    // A variety of terms to populate a nice diverse pool
    final searchTerms = ['press', 'squat', 'curl', 'row', 'raise', 'extension', 'fly', 'crunch', 'plank', 'lunge'];
    final List<ExerciseModel> all = [];
    final seen = <String>{};

    for (final term in searchTerms) {
      if (all.length >= limit) break;
      try {
        final url = Uri.parse('$_baseUrl/exercise/search/?term=$term');
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final List<dynamic> suggestions = data['suggestions'] ?? [];
          
          for (final suggestion in suggestions) {
            final item = suggestion['data'];
            final name = item['name'] as String?;
            if (name != null && !seen.contains(name.toLowerCase())) {
              seen.add(name.toLowerCase());
              
              String? image = item['image_thumbnail'] ?? item['image'];
              if (image != null && image.isNotEmpty && !image.startsWith('http')) {
                image = 'https://wger.de$image';
              }

              all.add(ExerciseModel(
                id: 'wger_${item['base_id'] ?? item['id'] ?? _uuid.v4()}',
                name: name,
                description: 'Exercise loaded from wger.de database.',
                duration: 45,
                reps: 12,
                sets: 3,
                calories: 15.0,
                muscleGroup: item['category'] ?? 'Full Body',
                difficulty: 'Intermediate',
                imageUrl: image,
                metValue: 5.0,
              ));
            }
          }
        }
      } catch (_) {}
    }

    _cachedExercises = all;
    return all;
  }

  /// Fetches exercises filtered by our muscle-group string label.
  Future<List<ExerciseModel>> fetchByMuscleGroup(String muscleGroup, {int limit = 40}) async {
    final all = await fetchExercises(limit: 150); // get everything
    return all
        .where((e) => e.muscleGroup.toLowerCase() == muscleGroup.toLowerCase() || 
                      e.muscleGroup.toLowerCase().contains(muscleGroup.toLowerCase()))
        .toList();
  }

  /// Clears the in-memory cache (e.g. for pull-to-refresh).
  void clearCache() {
    _cachedExercises = null;
  }
}
