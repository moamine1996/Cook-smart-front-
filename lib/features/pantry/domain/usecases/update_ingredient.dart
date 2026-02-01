// domain/usecases/update_ingredient.dart
import 'package:dartz/dartz.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class UpdateIngredientParams {
  final int userId;
  final int ingredientId;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate;
  final String? location;
  final String? notes;

  UpdateIngredientParams({
    required this.userId,
    required this.ingredientId,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
  });
}

class UpdateIngredient {
  final PantryRepository repository;

  UpdateIngredient(this.repository);

  Future<Either<Failure, void>> call(UpdateIngredientParams params) async {
    return await repository.updateIngredient(
      params.userId,
      params.ingredientId,
      params.quantity,
      params.unit,
      params.expiryDate,
      params.location,
      params.notes,
    );
  }
}