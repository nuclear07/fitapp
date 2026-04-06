import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://wger.de/api/v2/exerciseinfo/?language=2&limit=2&format=json');
  final response = await http.get(url);
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List<dynamic> results = data['results'] ?? [];
    if (results.isNotEmpty) {
      final jsonPrint = const JsonEncoder.withIndent('  ').convert(results[0]);
      print(jsonPrint);
    }
  } else {
    print('Failed with ${response.statusCode}');
  }
}
