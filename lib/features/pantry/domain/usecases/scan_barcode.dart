// scan_barcode.dart
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:dartz/dartz.dart';
import '../repositories/pantry_repository.dart';
import '/../../core/error/failures.dart';

class ScanBarcodeParams {
  final int userId;
  final String barcode;

  ScanBarcodeParams({
    required this.userId,
    required this.barcode,
  });
}

class ScanBarcode {
  final PantryRepository repository;

  ScanBarcode(this.repository);

  Future<Either<Failure, IngredientScanResponse>> call(ScanBarcodeParams params) async {
    return await repository.scanBarcode(params.userId, params.barcode);
  }
}