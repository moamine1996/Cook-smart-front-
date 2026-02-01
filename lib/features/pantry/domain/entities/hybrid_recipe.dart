import 'dart:convert';

import 'package:cook_smart/features/pantry/domain/entities/recipe.dart';
import 'package:cook_smart/features/pantry/services/recipe_service.dart';
import 'package:http/http.dart' as http;

class HybridRecipe {
  final Recipe recipe;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;
  final double matchPercentage;

  const HybridRecipe({
    required this.recipe,
    required this.matchedIngredients,
    required this.missingIngredients,
    required this.matchPercentage,
  });

  factory HybridRecipe.fromJson(Map<String, dynamic> json) {
    // Handle both nested recipe structure and flat structure
    Map<String, dynamic> recipeJson;
    
    if (json.containsKey('recipe')) {
      // Nested structure: {"recipe": {...}, "matchedIngredients": [...], ...}
      recipeJson = json['recipe'];
    } else {
      // Flat structure: recipe properties are at root level
      recipeJson = json;
    }

    // Parse matchedIngredients - could be null or empty
    final matchedIngredients = (json['matchedIngredients'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();

    // Parse missingIngredients - could be null or empty  
    final missingIngredients = (json['missingIngredients'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();

    // Parse matchPercentage - handle different field names
    final matchPercentage = (json['matchPercentage'] ?? json['match_percentage'] ?? 0.0).toDouble();

    return HybridRecipe(
      recipe: Recipe.fromJson(recipeJson),
      matchedIngredients: matchedIngredients,
      missingIngredients: missingIngredients,
      matchPercentage: matchPercentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipe': recipe.toJson(),
      'matchedIngredients': matchedIngredients,
      'missingIngredients': missingIngredients,
      'matchPercentage': matchPercentage,
    };
  }

  // Helper getters
  String get title => recipe.title;
  String? get imageUrl => recipe.imageUrl;
  int get totalTime => recipe.totalTime;
  String? get category => recipe.category;
  int? get servings => recipe.servings;
}

// If you need to handle the API response differently, add a DTO:
class HybridRecipeDTO {
  final Map<String, dynamic> recipe;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;
  final double matchPercentage;

  HybridRecipeDTO({
    required this.recipe,
    required this.matchedIngredients,
    required this.missingIngredients,
    required this.matchPercentage,
  });

  factory HybridRecipeDTO.fromJson(Map<String, dynamic> json) {
    return HybridRecipeDTO(
      recipe: json['recipe'] ?? json, // Handle both structures
      matchedIngredients: (json['matchedIngredients'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      missingIngredients: (json['missingIngredients'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      matchPercentage: (json['matchPercentage'] ?? json['match_percentage'] ?? 0.0)
          .toDouble(),
    );
  }

  HybridRecipe toDomain() {
    return HybridRecipe(
      recipe: Recipe.fromJson(recipe),
      matchedIngredients: matchedIngredients,
      missingIngredients: missingIngredients,
      matchPercentage: matchPercentage,
    );
  }
}

// Then update the service methods to use the DTO:
class EnhancedRecipeService extends RecipeService {
  @override
  Future<List<HybridRecipe>> matchRecipesFromPantry(int userId) async {
    final url = Uri.parse('$baseUrl/match/pantry/$userId');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) {
          final dto = HybridRecipeDTO.fromJson(json);
          return dto.toDomain();
        }).toList();
      } else {
        throw Exception('Failed to fetch recipes from pantry');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to connect to backend');
    }
  }
}