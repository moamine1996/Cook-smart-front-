// domain/usecases/add_ingredient.dart
import 'package:dartz/dartz.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class AddIngredientParams {
  final int userId;
  final String name;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate;
  final String? location;
  final String? notes;

  AddIngredientParams({
    required this.userId,
    required this.name,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
  });
}

class AddIngredient {
  final PantryRepository repository;

  AddIngredient(this.repository);

  Future<Either<Failure, void>> call(AddIngredientParams params) async {
    return await repository.addIngredient(
      params.userId,
      params.name,
      params.quantity,
      params.unit,
      params.expiryDate,
      params.location,
      params.notes,
    );
  }
}