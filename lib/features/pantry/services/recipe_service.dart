// services/recipe_service.dart
import 'dart:convert';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:http/http.dart' as http;

class RecipeService {
  final String baseUrl = "http://192.168.56.1:8080/recipes";

  /// Original method - match recipes by manual ingredient input
  Future<List<HybridRecipe>> matchRecipes(List<String> ingredients) async {
    final url = Uri.parse('$baseUrl/match');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ingredients': ingredients}),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => HybridRecipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch recipes: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception in matchRecipes: $e');
      throw Exception('Failed to connect to backend: $e');
    }
  }

  /// NEW: Match recipes using user's pantry
  Future<List<HybridRecipe>> matchRecipesFromPantry(int userId) async {
    final url = Uri.parse('$baseUrl/match/pantry/$userId');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => HybridRecipe.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // No recipes found
        return [];
      } else {
        throw Exception('Failed to fetch recipes from pantry: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Exception in matchRecipesFromPantry: $e');
      throw Exception('Failed to connect to backend: $e');
    }
  }

  /// NEW: Get recipes that can be made with ONLY pantry ingredients
  Future<List<HybridRecipe>> getExactMatchRecipes(int userId) async {
    final url = Uri.parse('$baseUrl/match/pantry/$userId/exact');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => HybridRecipe.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // No exact match recipes found
        return [];
      } else {
        throw Exception('No exact match recipes found: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Exception in getExactMatchRecipes: $e');
      rethrow;
    }
  }

  /// NEW: Get recipes where user is missing at most N ingredients
  Future<List<HybridRecipe>> getRecipesWithMaxMissing(
      int userId, int maxMissing) async {
    final url = Uri.parse('$baseUrl/match/pantry/$userId/max-missing/$maxMissing');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => HybridRecipe.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // No recipes found with this criteria
        return [];
      } else {
        throw Exception('Failed to fetch recipes: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Exception in getRecipesWithMaxMissing: $e');
      rethrow;
    }
  }

  /// NEW: Get ingredient suggestions to unlock more recipes
  Future<List<String>> getSuggestedIngredients(int userId, {int limit = 10}) async {
    final url = Uri.parse('$baseUrl/suggestions/ingredients/$userId?limit=$limit');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((item) => item.toString()).toList();
      } else if (response.statusCode == 404) {
        // No suggestions available
        return [];
      } else {
        throw Exception('Failed to get suggestions: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Exception in getSuggestedIngredients: $e');
      return []; // Return empty list instead of throwing
    }
  }

  /// Health check
  Future<bool> checkHealth() async {
    final url = Uri.parse('$baseUrl/health');
    try {
      final response = await http.get(url, headers: {
        'Accept': 'application/json',
      });

      return response.statusCode == 200;
    } catch (e) {
      print('Health check failed: $e');
      return false;
    }
  }
}