/// Model for a food item used in nutrition tracking.
class FoodModel {
  final String id;
  final String name;
  final double calories;
  final double protein; // grams
  final double carbs; // grams
  final double fats; // grams
  final String servingSize;
  final String? barcode;
  final String? imageUrl;

  const FoodModel({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.servingSize,
    this.barcode,
    this.imageUrl,
  });

  factory FoodModel.fromMap(Map<String, dynamic> map, String id) {
    return FoodModel(
      id: id,
      name: map['name'] ?? '',
      calories: (map['calories'] as num?)?.toDouble() ?? 0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0,
      fats: (map['fats'] as num?)?.toDouble() ?? 0,
      servingSize: map['servingSize'] ?? '1 serving',
      barcode: map['barcode'],
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'servingSize': servingSize,
      'barcode': barcode,
      'imageUrl': imageUrl,
    };
  }

  /// Total macro calories: protein*4 + carbs*4 + fats*9
  double get macroCalories => (protein * 4) + (carbs * 4) + (fats * 9);

  FoodModel copyWith({
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    String? servingSize,
    String? barcode,
    String? imageUrl,
  }) {
    return FoodModel(
      id: id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      servingSize: servingSize ?? this.servingSize,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
