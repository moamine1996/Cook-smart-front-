// domain/entities/user_ingredient.dart
import 'ingredient.dart';

class UserIngredient {
  final int id;
  final int userId;
  final Ingredient ingredient;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate;
  final String? location;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserIngredient({
    required this.id,
    required this.userId,
    required this.ingredient,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  // Convenience getters for ingredient properties
  String get name => ingredient.name;
  String? get description => ingredient.description;
  String? get category => ingredient.category;
  String? get imageUrl => ingredient.imageUrl;
  String? get barcode => ingredient.barcode;
  int get ingredientId => ingredient.id;

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isExpiringSoon =>
      expiryDate != null &&
      expiryDate!.difference(DateTime.now()).inDays <= 3 &&
      !isExpired;

  factory UserIngredient.fromJson(Map<String, dynamic> json) {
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

    return UserIngredient(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      ingredient: parseIngredient(json),
      quantity: json['quantity'] != null 
          ? (json['quantity'] is int ? (json['quantity'] as int).toDouble() 
             : json['quantity'] is num ? (json['quantity'] as num).toDouble() 
             : null) 
          : null,
      unit: json['unit'] as String?,
      expiryDate: json['expiryDate'] != null 
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ingredient_id': ingredient.id,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().substring(0, 10),
      'location': location,
      'notes': notes,
      // Include ingredient details if needed
      'ingredient_name': ingredient.name,
      'ingredient_category': ingredient.category,
      'ingredient_image_url': ingredient.imageUrl,
      'ingredient_barcode': ingredient.barcode,
    };
  }

  // For creating new user ingredients
  Map<String, dynamic> toCreateJson() {
    return {
      'user_id': userId,
      'ingredient_id': ingredient.id,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().substring(0, 10),
      'location': location,
      'notes': notes,
    };
  }

  // For updating existing user ingredients
  Map<String, dynamic> toUpdateJson() {
    return {
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().substring(0, 10),
      'location': location,
      'notes': notes,
    };
  }

  UserIngredient copyWith({
    int? id,
    int? userId,
    Ingredient? ingredient,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserIngredient(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ingredient: ingredient ?? this.ingredient,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserIngredient(id: $id, userId: $userId, ingredient: $ingredient, quantity: $quantity, unit: $unit, expiryDate: $expiryDate, location: $location, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is UserIngredient &&
        other.id == id &&
        other.userId == userId &&
        other.ingredient == ingredient &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.expiryDate == expiryDate &&
        other.location == location &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        ingredient.hashCode ^
        quantity.hashCode ^
        unit.hashCode ^
        expiryDate.hashCode ^
        location.hashCode ^
        notes.hashCode;
  }
}