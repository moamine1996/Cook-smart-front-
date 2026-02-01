// data/datasources/pantry_remote_datasource.dart
import 'package:cook_smart/features/pantry/services/pantry_service.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/user_ingredient.dart';
import '../models/ingredient_scan_response.dart';
import '/../../core/error/exceptions.dart';

abstract class PantryRemoteDataSource {
  Future<List<UserIngredient>> getUserIngredients(int userId);
  Future<UserIngredient> addIngredient(
    int userId,
    String name,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  );
  Future<UserIngredient> updateIngredient(
    int userId,
    int ingredientId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  );
  Future<void> deleteIngredient(int userId, int ingredientId);
  Future<IngredientScanResponse> scanBarcode(int userId, String barcode);
  Future<List<IngredientScanResponse>> scanImage(int userId, XFile image);
}

class PantryRemoteDataSourceImpl implements PantryRemoteDataSource {
  // Use your actual PantryService type
  final PantryService pantryService;

  PantryRemoteDataSourceImpl({required this.pantryService});

  @override
  Future<List<UserIngredient>> getUserIngredients(int userId) async {
    try {
      return await pantryService.getUserIngredients(userId);
    } catch (e) {
      throw ServerException('Failed to get ingredients: $e');
    }
  }

  @override
  Future<UserIngredient> addIngredient(
    int userId,
    String name,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  ) async {
    try {
      return await pantryService.addIngredient(
        userId,
        name,
        quantity,
        unit,
        expiryDate,
        location,
        // Note: Old service doesn't have notes parameter for addIngredient
        // You might need to update your backend or handle this differently
      );
    } catch (e) {
      throw ServerException('Failed to add ingredient: $e');
    }
  }

  @override
  Future<UserIngredient> updateIngredient(
    int userId,
    int ingredientId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  ) async {
    try {
      return await pantryService.updateIngredient(
        userId,
        ingredientId,
        quantity,
        unit,
        expiryDate,
        location,
        notes,
      );
    } catch (e) {
      throw ServerException('Failed to update ingredient: $e');
    }
  }

  @override
  Future<void> deleteIngredient(int userId, int ingredientId) async {
    try {
      await pantryService.deleteIngredient(userId, ingredientId);
    } catch (e) {
      throw ServerException('Failed to delete ingredient: $e');
    }
  }

  Future<IngredientScanResponse> scanBarcode(int userId, String barcode) async {
  try {
    print('DEBUG: Calling scanBarcode API with barcode: $barcode');
    final response = await pantryService.scanBarcode(userId, barcode);
    print('DEBUG: API response: ${response.toJson()}');
    return response;
  } catch (e) {
    print('DEBUG: scanBarcode caught exception: $e');
    print('DEBUG: Exception type: ${e.runtimeType}');
    // print('DEBUG: Stack trace: ${e.stackTrace}');
    throw ServerException('Failed to scan barcode: $e');
  }
}

  @override
  Future<List<IngredientScanResponse>> scanImage(int userId, XFile image) async {
    try {
      return await pantryService.scanImage(userId, image);
    } catch (e) {
      throw ServerException('Failed to scan image: $e');
    }
  }
}