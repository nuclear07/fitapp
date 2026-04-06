import 'package:fitpro/services/api/wger_api_service.dart';

void main() async {
  print('Starting Wger API test...');
  final api = WgerApiService();
  try {
    final exercises = await api.fetchExercises(limit: 5);
    print('Fetched ${exercises.length} exercises');
    for (var e in exercises) {
      print('- ${e.name} (${e.muscleGroup})');
    }
  } catch (e, stack) {
    print('Error: $e');
    print(stack);
  }
}
