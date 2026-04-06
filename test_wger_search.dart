import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://wger.de/api/v2/exercise/search/?term=e');
  final response = await http.get(url);
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List<dynamic> suggestions = data['suggestions'] ?? [];
    print('Found ${suggestions.length} items');
    for (var i = 0; i < 3 && i < suggestions.length; i++) {
        print(suggestions[i]);
    }
  } else {
    print('Failed with ${response.statusCode}');
  }
}
