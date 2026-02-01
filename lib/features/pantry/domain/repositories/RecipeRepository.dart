// data/repositories/recipe_repository.dart
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';

abstract class RecipeRepository {
  Future<List<HybridRecipe>> getRecipesFromPantry(int userId);
  Future<List<HybridRecipe>> getExactMatchRecipes(int userId);
  Future<List<HybridRecipe>> getRecipesWithMaxMissing(int userId, int maxMissing);
  Future<List<String>> getSuggestedIngredients(int userId, {int limit = 10});
}