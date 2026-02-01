// data/repositories/pantry_repository_impl.dart
import 'package:cook_smart/core/error/exceptions.dart';
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/user_ingredient.dart';
import '../../domain/repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';
import '../datasources/pantry_remote_datasource.dart';


class PantryRepositoryImpl implements PantryRepository {
  final PantryRemoteDataSource remoteDataSource;

  PantryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<UserIngredient>>> getUserIngredients(
    int userId,
  ) async {
    try {
      final ingredients = await remoteDataSource.getUserIngredients(userId);
      return Right(ingredients);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addIngredient(
    int userId,
    String name,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  ) async {
    try {
      await remoteDataSource.addIngredient(
        userId,
        name,
        quantity,
        unit,
        expiryDate,
        location,
        notes,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateIngredient(
    int userId,
    int ingredientId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
  ) async {
    try {
      await remoteDataSource.updateIngredient(
        userId,
        ingredientId,
        quantity,
        unit,
        expiryDate,
        location,
        notes,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteIngredient(
    int userId,
    int ingredientId,
  ) async {
    try {
      await remoteDataSource.deleteIngredient(userId, ingredientId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, IngredientScanResponse>> scanBarcode(
    int userId,
    String barcode,
  ) async {
    try {
      final result = await remoteDataSource.scanBarcode(userId, barcode);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ScanFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<IngredientScanResponse>>> scanImage(
    int userId,
    XFile image,
  ) async {
    try {
      final results = await remoteDataSource.scanImage(userId, image);
      return Right(results);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ImageProcessingFailure(e.toString()));
    }
  }
}