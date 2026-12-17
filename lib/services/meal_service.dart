import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php?s=${Uri.encodeQueryComponent(query)}');
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];

    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
