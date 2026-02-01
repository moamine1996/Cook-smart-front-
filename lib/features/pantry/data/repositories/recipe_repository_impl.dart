// data/repositories/recipe_repository_impl.dart
import 'package:cook_smart/features/pantry/domain/repositories/RecipeRepository.dart';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:cook_smart/features/pantry/services/recipe_service.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeService _recipeService;

  RecipeRepositoryImpl({required RecipeService recipeService})
      : _recipeService = recipeService;

  @override
  Future<List<HybridRecipe>> getRecipesFromPantry(int userId) async {
    return await _recipeService.matchRecipesFromPantry(userId);
  }

  @override
  Future<List<HybridRecipe>> getExactMatchRecipes(int userId) async {
    return await _recipeService.getExactMatchRecipes(userId);
  }

  @override
  Future<List<HybridRecipe>> getRecipesWithMaxMissing(int userId, int maxMissing) async {
    return await _recipeService.getRecipesWithMaxMissing(userId, maxMissing);
  }

  @override
  Future<List<String>> getSuggestedIngredients(int userId, {int limit = 10}) async {
    return await _recipeService.getSuggestedIngredients(userId, limit: limit);
  }
}