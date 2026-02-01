// domain/usecases/delete_ingredient.dart
import 'package:dartz/dartz.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class DeleteIngredientParams {
  final int userId;
  final int ingredientId;

  DeleteIngredientParams({
    required this.userId,
    required this.ingredientId,
  });
}

class DeleteIngredient {
  final PantryRepository repository;

  DeleteIngredient(this.repository);

  Future<Either<Failure, void>> call(DeleteIngredientParams params) async {
    return await repository.deleteIngredient(
      params.userId,
      params.ingredientId,
    );
  }
}