import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../constants/api_endpoints.dart';

class MealApiService {
  MealApiService._();
  
  static final MealApiService instance = MealApiService._();
  
  factory MealApiService() => instance;

  Future<List<Category>> getCategories() async {
    try {
      final uri = Uri.parse(ApiEndpoints.categories());
      
      final response = await http.get(uri).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - check your internet connection');
        },
      );
      
      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw Exception('Empty response from server');
        }
        
        final data = json.decode(response.body) as Map<String, dynamic>;
        
        if (data == null) {
          throw Exception('Null data received from server');
        }
        
        final List<dynamic> categoriesJson = data['categories'] ?? [];
        
        if (categoriesJson.isEmpty) {
          throw Exception('No categories found in response');
        }
        
        return categoriesJson.map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load categories: Status code ${response.statusCode}');
      }
    } on FormatException catch (e) {
      throw Exception('Error parsing JSON: $e');
    } catch (e) {
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('socketexception') || 
          errorString.contains('failed host lookup')) {
        throw Exception('Network error: Cannot reach the server. Please check your internet connection.');
      }
      rethrow;
    }
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.mealsByCategory(category)),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<dynamic> mealsJson = data['meals'] ?? [];
        return mealsJson.map((json) => Meal.fromFilterJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load meals: Status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching meals: $e');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.searchMeals(query)),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<dynamic> mealsJson = data['meals'] ?? [];
        if (mealsJson.isEmpty) {
          return [];
        }
        return mealsJson.map((json) => Meal.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Error searching meals: $e');
    }
  }

  Future<Meal> getMealById(String id) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.mealById(id)),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<dynamic> mealsJson = data['meals'] ?? [];
        if (mealsJson.isNotEmpty) {
          return Meal.fromJson(mealsJson[0] as Map<String, dynamic>);
        } else {
          throw Exception('Meal not found');
        }
      } else {
        throw Exception('Failed to load meal: Status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching meal: $e');
    }
  }

  Future<Meal> getRandomMeal() async {
    try {
      final response = await http.get(Uri.parse(ApiEndpoints.randomMeal()));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<dynamic> mealsJson = data['meals'] ?? [];
        if (mealsJson.isNotEmpty) {
          return Meal.fromJson(mealsJson[0] as Map<String, dynamic>);
        } else {
          throw Exception('No random meal found');
        }
      } else {
        throw Exception('Failed to load random meal: Status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching random meal: $e');
    }
  }
}

