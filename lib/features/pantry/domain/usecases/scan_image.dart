// scan_image.dart
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class ScanImageParams {
  final int userId;
  final XFile image;

  ScanImageParams({
    required this.userId,
    required this.image,
  });
}

class ScanImage {
  final PantryRepository repository;

  ScanImage(this.repository);

  Future<Either<Failure, List<IngredientScanResponse>>> call(ScanImageParams params) async {
    return await repository.scanImage(params.userId, params.image);
  }
}