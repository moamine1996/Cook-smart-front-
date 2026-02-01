// services/pantry_service.dart
import 'dart:convert';
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../domain/entities/user_ingredient.dart';

class PantryService {
  final String baseUrl = "http://192.168.56.1:8080/api";

  Future<List<UserIngredient>> getUserIngredients(int userId) async {
    final url = Uri.parse('$baseUrl/pantry/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => UserIngredient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load ingredients');
    }
  }

  Future<UserIngredient> addIngredient(
    int userId,
    String name,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
  ) async {
    final url = Uri.parse('$baseUrl/pantry/$userId');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'ingredientName': name,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate?.toIso8601String(),
        'location': location,
      }),
    );

    if (response.statusCode == 200) {
      return UserIngredient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add ingredient');
    }
  }

  Future<UserIngredient> updateIngredient(
    int userId,
    int ingredientId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  ) async {
    final url = Uri.parse('$baseUrl/pantry/$userId/$ingredientId');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate?.toIso8601String(),
        'location': location,
        'notes': notes,
      }),
    );

    if (response.statusCode == 200) {
      return UserIngredient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update ingredient');
    }
  }

  Future<void> deleteIngredient(int userId, int ingredientId) async {
    final url = Uri.parse('$baseUrl/pantry/$userId/$ingredientId');
    final response = await http.delete(url);

    if (response.statusCode != 204) {
      throw Exception('Failed to delete ingredient');
    }
  }

  Future<IngredientScanResponse> scanBarcode(int userId, String barcode) async {
    final url = Uri.parse('$baseUrl/pantry/$userId/scan/barcode');
    print('DEBUG: Service calling: $url');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'barcode': barcode}),
    );

    print('DEBUG: Service response status: ${response.statusCode}');
    print('DEBUG: Service response body: ${response.body}');
    
    if (response.statusCode == 200) {
      try {
        final json = jsonDecode(response.body);
        return IngredientScanResponse.fromJson(json);
      } catch (e) {
        print('DEBUG: JSON parsing error in service: $e');
        // Return a default response instead of throwing
        return IngredientScanResponse(
          name: 'Scanned Item',
          barcode: barcode,
          location: 'Pantry',
        );
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  Future<List<IngredientScanResponse>> scanImage(int userId, XFile image) async {
    final url = Uri.parse('$baseUrl/pantry/$userId/scan/image');
    
    var request = http.MultipartRequest('POST', url);
    request.files.add(
      await http.MultipartFile.fromPath('image', image.path),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => IngredientScanResponse.fromJson(json)).toList();
    } else {
      throw Exception('Failed to recognize image');
    }
  }

  Future<List<UserIngredient>> getExpiringSoon(int userId, {int days = 7}) async {
    final url = Uri.parse('$baseUrl/pantry/$userId/expiring?days=$days');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => UserIngredient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load expiring ingredients');
    }
  }
}