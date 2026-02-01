// domain/entities/ingredient.dart
class Ingredient {
  final int id;
  final String name;
  final String? description;
  final String? category;
  final String? imageUrl;
  final String? barcode;

  const Ingredient({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.imageUrl,
    this.barcode,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      category: json['category'] as String?,
      imageUrl: json['image_url'] as String?,
      barcode: json['barcode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'image_url': imageUrl,
      'barcode': barcode,
    };
  }
}