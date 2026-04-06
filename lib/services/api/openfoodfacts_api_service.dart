import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fitpro/models/food_model.dart';
import 'package:uuid/uuid.dart';

/// Service for fetching food data from the free OpenFoodFacts API.
///
/// API docs: https://world.openfoodfacts.org/
/// No authentication required.
class OpenFoodFactsApiService {
  static const String _baseUrl = 'https://world.openfoodfacts.org';
  final _uuid = const Uuid();

  /// In-memory cache to avoid repeated network calls.
  final Map<String, List<FoodModel>> _searchCache = {};

  /// Searches for food products by name.
  Future<List<FoodModel>> searchFood(String query, {int limit = 30}) async {
    if (query.trim().isEmpty) return [];

    final cacheKey = query.toLowerCase().trim();
    if (_searchCache.containsKey(cacheKey)) return _searchCache[cacheKey]!;

    try {
      final url = Uri.parse(
        '$_baseUrl/cgi/search.pl?search_terms=$cacheKey&search_simple=1&action=process&json=1&page_size=$limit&fields=product_name,nutriments,image_front_small_url,brands,serving_size,code',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return [];

      final data = json.decode(response.body);
      final List<dynamic> products = data['products'] ?? [];

      final results = <FoodModel>[];
      for (final product in products) {
        final name = product['product_name'] as String?;
        if (name == null || name.trim().isEmpty) continue;

        final nutriments = product['nutriments'] ?? {};
        final brand = (product['brands'] as String?) ?? '';
        final displayName = brand.isNotEmpty ? '$name ($brand)' : name.trim();

        results.add(FoodModel(
          id: _uuid.v4(),
          name: displayName,
          calories: _getNum(nutriments, 'energy-kcal_100g'),
          protein: _getNum(nutriments, 'proteins_100g'),
          carbs: _getNum(nutriments, 'carbohydrates_100g'),
          fats: _getNum(nutriments, 'fat_100g'),
          servingSize: (product['serving_size'] as String?) ?? '100g',
          imageUrl: product['image_front_small_url'] as String?,
          barcode: product['code'] as String?,
        ));
      }

      _searchCache[cacheKey] = results;
      return results;
    } catch (_) {
      return [];
    }
  }

  /// Returns a variety of common food items for the default food list.
  Future<List<FoodModel>> fetchPopularFoods() async {
    final terms = ['chicken', 'rice', 'banana', 'egg', 'milk', 'bread', 'apple', 'yogurt', 'oats', 'salmon'];
    final List<FoodModel> all = [];
    final seen = <String>{};

    for (final term in terms) {
      if (all.length >= 40) break;
      try {
        final results = await searchFood(term, limit: 5);
        for (final food in results) {
          if (!seen.contains(food.name.toLowerCase())) {
            seen.add(food.name.toLowerCase());
            all.add(food);
          }
        }
      } catch (_) {}
    }
    return all;
  }

  double _getNum(Map<String, dynamic> nutriments, String key) {
    final val = nutriments[key];
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }
}
