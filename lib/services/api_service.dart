import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<MealCategory>> fetchCategories() async {
    final res = await http.get(Uri.parse('$_base/categories.php'));
    if (res.statusCode != 200) throw Exception('Failed to load categories');
    final data = json.decode(res.body);
    final List list = data['categories'] ?? [];
    return list.map((e) => MealCategory.fromJson(e)).toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final res = await http.get(Uri.parse('$_base/filter.php?c=$category'));
    if (res.statusCode != 200) throw Exception('Failed to load meals');
    final data = json.decode(res.body);
    final List list = data['meals'] ?? [];
    return list.map((e) => MealSummary.fromJson(e)).toList();
  }

  Future<List<MealSummary>> searchMealsInCategory(String query, String category) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    final res = await http.get(Uri.parse('$_base/search.php?s=$q'));
    if (res.statusCode != 200) throw Exception('Search failed');
    final data = json.decode(res.body);
    final List list = data['meals'] ?? [];
    final filtered = list.where((m) => (m['strCategory'] ?? '') == category).toList();
    return filtered.map((e) => MealSummary(
      id: e['idMeal'] ?? '',
      name: e['strMeal'] ?? '',
      thumb: e['strMealThumb'] ?? '',
    )).toList();
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final res = await http.get(Uri.parse('$_base/lookup.php?i=$id'));
    if (res.statusCode != 200) throw Exception('Failed to load details');
    final data = json.decode(res.body);
    final meal = (data['meals'] ?? [])[0];
    return MealDetail.fromJson(meal);
  }

  Future<MealDetail> fetchRandomMeal() async {
    final res = await http.get(Uri.parse('$_base/random.php'));
    if (res.statusCode != 200) throw Exception('Failed to load random meal');
    final data = json.decode(res.body);
    final meal = (data['meals'] ?? [])[0];
    return MealDetail.fromJson(meal);
  }
}
