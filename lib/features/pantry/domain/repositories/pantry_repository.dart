// domain/repositories/pantry_repository.dart
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../entities/user_ingredient.dart';
import '/../../core/error/failures.dart';

abstract class PantryRepository {
  Future<Either<Failure, List<UserIngredient>>> getUserIngredients(
    int userId, 
  );

  Future<Either<Failure, void>> addIngredient(
    int userId,
    String name,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  );

  Future<Either<Failure, void>> updateIngredient(
    int userId, 
    int ingredientId, 
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  );

  Future<Either<Failure, void>> deleteIngredient(
    int userId, 
    int ingredientId,
  );

  Future<Either<Failure, IngredientScanResponse>> scanBarcode(
    int userId, 
    String barcode,
  );

  Future<Either<Failure, List<IngredientScanResponse>>> scanImage(
    int userId, 
    XFile image,
  );
}