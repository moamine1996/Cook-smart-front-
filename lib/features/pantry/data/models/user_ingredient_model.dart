// data/models/user_ingredient_model.dart
import '../../domain/entities/user_ingredient.dart';
import '../../domain/entities/ingredient.dart';

class UserIngredientModel extends UserIngredient {
  const UserIngredientModel({
    required super.id,
    required super.userId,
    required super.ingredient,
    super.quantity,
    super.unit,
    super.expiryDate,
    super.location,
    super.notes,
    super.createdAt,
    super.updatedAt,
  });

  factory UserIngredientModel.fromJson(Map<String, dynamic> json) {
    // Parse ingredient from JSON
    Ingredient parseIngredient(Map<String, dynamic> json) {
      return Ingredient(
        id: json['ingredient_id'] as int? ?? json['ingredientId'] as int? ?? 0,
        name: json['ingredient_name'] as String? ?? 
              json['ingredientName'] as String? ?? 
              json['name'] as String? ?? '',
        description: json['ingredient_description'] as String? ?? 
                     json['description'] as String?,
        category: json['ingredient_category'] as String? ?? 
                  json['category'] as String?,
        imageUrl: json['ingredient_image_url'] as String? ?? 
                  json['image_url'] as String? ?? 
                  json['imageUrl'] as String?,
        barcode: json['ingredient_barcode'] as String? ?? 
                 json['barcode'] as String?,
      );
    }

    // Parse expiry_date (DATE format)
    DateTime? parseExpiryDate(dynamic dateValue) {
      if (dateValue == null) return null;
      
      final dateString = dateValue.toString();
      if (dateString.isEmpty) return null;
      
      // Try parsing as ISO string first
      DateTime? parsed = DateTime.tryParse(dateString);
      if (parsed != null) return parsed;
      
      // Try parsing as date-only (YYYY-MM-DD)
      if (dateString.contains('-') && dateString.split('-').length == 3) {
        parsed = DateTime.tryParse('${dateString}T00:00:00');
      }
      
      return parsed;
    }

    // Parse timestamps
    DateTime? parseTimestamp(dynamic timestamp) {
      if (timestamp == null) return null;
      return DateTime.tryParse(timestamp.toString());
    }

    return UserIngredientModel(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      ingredient: parseIngredient(json),
      quantity: json['quantity'] != null 
          ? (json['quantity'] is int ? (json['quantity'] as int).toDouble() 
             : json['quantity'] is num ? (json['quantity'] as num).toDouble() 
             : double.tryParse(json['quantity'].toString()))
          : null,
      unit: json['unit'] as String?,
      expiryDate: parseExpiryDate(json['expiry_date'] ?? json['expiryDate']),
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      createdAt: parseTimestamp(json['created_at'] ?? json['createdAt']),
      updatedAt: parseTimestamp(json['updated_at'] ?? json['updatedAt']),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ingredient_id': ingredient.id,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().split('T').first,
      'location': location,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      // Include ingredient details for convenience
      'ingredient_name': ingredient.name,
      'ingredient_description': ingredient.description,
      'ingredient_category': ingredient.category,
      'ingredient_image_url': ingredient.imageUrl,
      'ingredient_barcode': ingredient.barcode,
    };
  }

  // For creating new user ingredients (API request)
  Map<String, dynamic> toCreateJson() {
    return {
      'user_id': userId,
      'ingredient_id': ingredient.id,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().split('T').first,
      'location': location,
      'notes': notes,
    };
  }

  // For updating existing user ingredients (API request)
  Map<String, dynamic> toUpdateJson() {
    return {
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().split('T').first,
      'location': location,
      'notes': notes,
    };
  }

  // Helper method to convert from domain entity
  factory UserIngredientModel.fromEntity(UserIngredient entity) {
    return UserIngredientModel(
      id: entity.id,
      userId: entity.userId,
      ingredient: entity.ingredient,
      quantity: entity.quantity,
      unit: entity.unit,
      expiryDate: entity.expiryDate,
      location: entity.location,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Helper to create a model with partial ingredient data
  factory UserIngredientModel.fromPartial({
    required int id,
    required int userId,
    required int ingredientId,
    required String ingredientName,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserIngredientModel(
      id: id,
      userId: userId,
      ingredient: Ingredient(
        id: ingredientId,
        name: ingredientName,
      ),
      quantity: quantity,
      unit: unit,
      expiryDate: expiryDate,
      location: location,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

// Optionally, if you still need a separate model for joined queries with all details:
class UserIngredientWithFullDetailsModel extends UserIngredientModel {
  const UserIngredientWithFullDetailsModel({
    required super.id,
    required super.userId,
    required super.ingredient,
    super.quantity,
    super.unit,
    super.expiryDate,
    super.location,
    super.notes,
    super.createdAt,
    super.updatedAt,
  });

  factory UserIngredientWithFullDetailsModel.fromJson(Map<String, dynamic> json) {
    // Parse full ingredient details
    Ingredient parseIngredient(Map<String, dynamic> json) {
      return Ingredient(
        id: json['ingredient_id'] as int? ?? 0,
        name: json['ingredient_name'] as String? ?? '',
        description: json['ingredient_description'] as String?,
        category: json['ingredient_category'] as String?,
        imageUrl: json['ingredient_image_url'] as String?,
        barcode: json['ingredient_barcode'] as String?,
      );
    }

    return UserIngredientWithFullDetailsModel(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      ingredient: parseIngredient(json),
      quantity: json['quantity'] != null 
          ? (json['quantity'] is int ? (json['quantity'] as int).toDouble() 
             : json['quantity'] is num ? (json['quantity'] as num).toDouble() 
             : null)
          : null,
      unit: json['unit'] as String?,
      expiryDate: json['expiry_date'] != null 
          ? DateTime.tryParse('${json['expiry_date']}T00:00:00')
          : null,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}