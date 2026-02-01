// models/ingredient_scan_response.dart

/// Response model for barcode and image scanning
/// Must match Java IngredientScanResponse DTO
class IngredientScanResponse {
  final int? id; // UserIngredient ID
  final int? ingredientId; // Ingredient ID
  final String? name;
  final String? category;
  final String? barcode;
  final String? brand;
  final String? weight;
  final String? imageUrl;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate; // Changed from suggestedExpiryDate
  final String? location;
  final String? notes;
  final bool? isNewIngredient; // Changed from newIngredient
  final bool? alreadyInPantry;

  IngredientScanResponse({
    this.id,
    this.ingredientId,
    this.name,
    this.category,
    this.barcode,
    this.brand,
    this.weight,
    this.imageUrl,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
    this.isNewIngredient,
    this.alreadyInPantry,
  });

  factory IngredientScanResponse.fromJson(Map<String, dynamic> json) {
    return IngredientScanResponse(
      id: json['id'] != null ? json['id'] as int : null,
      ingredientId: json['ingredientId'] != null ? json['ingredientId'] as int : null,
      name: json['name'] as String?,
      category: json['category'] as String?,
      barcode: json['barcode'] as String?,
      brand: json['brand'] as String?,
      weight: json['weight'] as String?,
      imageUrl: json['imageUrl'] as String?,
      quantity: json['quantity'] != null 
          ? (json['quantity'] as num).toDouble() 
          : null,
      unit: json['unit'] as String?,
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      isNewIngredient: json['newIngredient'] as bool? ?? false,
      alreadyInPantry: json['alreadyInPantry'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingredientId': ingredientId,
      'name': name,
      'category': category,
      'barcode': barcode,
      'brand': brand,
      'weight': weight,
      'imageUrl': imageUrl,
      'quantity': quantity,
      'unit': unit,
      'expiryDate': expiryDate?.toIso8601String(),
      'location': location,
      'notes': notes,
      'newIngredient': isNewIngredient,
      'alreadyInPantry': alreadyInPantry,
    };
  }

}