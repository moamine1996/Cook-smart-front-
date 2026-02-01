// domain/usecases/get_user_ingredients.dart
import 'package:dartz/dartz.dart';
import '../entities/user_ingredient.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class GetUserIngredientsParams {
  final int userId;

  GetUserIngredientsParams({required this.userId});
}

class GetUserIngredients {
  final PantryRepository repository;

  GetUserIngredients(this.repository);

  Future<Either<Failure, List<UserIngredient>>> call(
    GetUserIngredientsParams params,
  ) async {
    return await repository.getUserIngredients(params.userId);
  }
}