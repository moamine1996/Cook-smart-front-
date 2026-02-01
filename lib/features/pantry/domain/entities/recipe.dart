// domain/entities/recipe.dart
class Recipe {
  final String id;
  final String title;
  final String? description;
  final String? imageUrl;
  final List<String> ingredients;
  final List<String> instructions;
  final int? prepTime; // in minutes
  final int? cookTime; // in minutes
  final int? servings;
  final String? category; // breakfast, lunch, dinner, snack
  final String? cuisine;
  final double? rating;
  final int? reviewCount;
  final bool isFromApi; // true if from external API, false if from database

  const Recipe({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
    this.ingredients = const [],
    this.instructions = const [],
    this.prepTime,
    this.cookTime,
    this.servings,
    this.category,
    this.cuisine,
    this.rating,
    this.reviewCount,
    this.isFromApi = true,
  });

  int get totalTime => (prepTime ?? 0) + (cookTime ?? 0);

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      ingredients: (json['ingredients'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      instructions: (json['instructions'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      prepTime: json['prepTime'] ?? json['prep_time'],
      cookTime: json['cookTime'] ?? json['cook_time'],
      servings: json['servings'],
      category: json['category'],
      cuisine: json['cuisine'],
      rating: json['rating']?.toDouble(),
      reviewCount: json['reviewCount'] ?? json['review_count'],
      isFromApi: json['isFromApi'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'instructions': instructions,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'category': category,
      'cuisine': cuisine,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFromApi': isFromApi,
    };
  }
}
