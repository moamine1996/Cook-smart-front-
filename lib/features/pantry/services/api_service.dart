import 'dart:convert';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Use 127.0.0.1 for Flutter Web
  final String baseUrl = "http://192.168.56.1:8080/recipes";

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
        // Print the actual status code and body for debugging
        print('Error ${response.statusCode}: ${response.body}');
        throw Exception('Failed to fetch recipes');
      }
    } catch (e) {
      // Catch network errors, CORS issues, etc.
      print('Exception: $e');
      throw Exception('Failed to connect to backend. Make sure it is running and CORS is enabled.');
    }
  }
}

