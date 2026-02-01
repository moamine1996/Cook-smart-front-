// bloc/recipe/recipe_bloc.dart
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:equatable/equatable.dart';

abstract class RecipeEvent extends Equatable {
  const RecipeEvent();

  @override
  List<Object> get props => [];
}

class LoadRecipesFromPantry extends RecipeEvent {
  final int userId;
  final String? categoryFilter;

  const LoadRecipesFromPantry(this.userId, {this.categoryFilter});

  @override
  List<Object> get props => [userId, categoryFilter ?? ''];
}

class LoadExactMatchRecipes extends RecipeEvent {
  final int userId;

  const LoadExactMatchRecipes(this.userId);

  @override
  List<Object> get props => [userId];
}

class LoadRecipesWithMaxMissing extends RecipeEvent {
  final int userId;
  final int maxMissing;

  const LoadRecipesWithMaxMissing(this.userId, this.maxMissing);

  @override
  List<Object> get props => [userId, maxMissing];
}

class LoadSuggestedIngredients extends RecipeEvent {
  final int userId;
  final int limit;

  const LoadSuggestedIngredients(this.userId, {this.limit = 10});

  @override
  List<Object> get props => [userId, limit];
}

abstract class RecipeState extends Equatable {
  const RecipeState();

  @override
  List<Object> get props => [];
}

class RecipeInitial extends RecipeState {}

class RecipeLoading extends RecipeState {}

class RecipeLoaded extends RecipeState {
  final List<HybridRecipe> recipes;
  final String filterType; // 'all', 'exact', 'max_missing'
  final int? maxMissing;

  const RecipeLoaded({
    required this.recipes,
    this.filterType = 'all',
    this.maxMissing,
  });

  @override
  List<Object> get props => [recipes, filterType, maxMissing ?? 0];
}

class SuggestedIngredientsLoaded extends RecipeState {
  final List<String> suggestedIngredients;

  const SuggestedIngredientsLoaded(this.suggestedIngredients);

  @override
  List<Object> get props => [suggestedIngredients];
}

class RecipeError extends RecipeState {
  final String message;

  const RecipeError(this.message);

  @override
  List<Object> get props => [message];
}