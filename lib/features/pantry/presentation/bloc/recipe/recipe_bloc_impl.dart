// bloc/recipe/recipe_bloc_impl.dart
import 'package:cook_smart/features/pantry/domain/repositories/RecipeRepository.dart';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeBloc extends Bloc<RecipeEvent, RecipeState> {
  final RecipeRepository recipeRepository;

  RecipeBloc({required this.recipeRepository}) : super(RecipeInitial()) {
    on<LoadRecipesFromPantry>(_onLoadRecipesFromPantry);
    on<LoadExactMatchRecipes>(_onLoadExactMatchRecipes);
    on<LoadRecipesWithMaxMissing>(_onLoadRecipesWithMaxMissing);
    on<LoadSuggestedIngredients>(_onLoadSuggestedIngredients);
  }

  Future<void> _onLoadRecipesFromPantry(
    LoadRecipesFromPantry event,
    Emitter<RecipeState> emit,
  ) async {
    try {
      emit(RecipeLoading());
      final recipes = await recipeRepository.getRecipesFromPantry(event.userId);
      
      // Apply category filter if specified
      List<HybridRecipe> filteredRecipes = recipes;
      if (event.categoryFilter != null && event.categoryFilter!.isNotEmpty) {
        filteredRecipes = recipes.where((recipe) {
          return recipe.recipe.category?.toLowerCase() == 
                 event.categoryFilter!.toLowerCase();
        }).toList();
      }
      
      emit(RecipeLoaded(recipes: filteredRecipes, filterType: 'all'));
    } catch (e) {
      emit(RecipeError('Failed to load recipes: $e'));
    }
  }

  Future<void> _onLoadExactMatchRecipes(
    LoadExactMatchRecipes event,
    Emitter<RecipeState> emit,
  ) async {
    try {
      emit(RecipeLoading());
      final recipes = await recipeRepository.getExactMatchRecipes(event.userId);
      emit(RecipeLoaded(recipes: recipes, filterType: 'exact'));
    } catch (e) {
      emit(RecipeError('Failed to load exact match recipes: $e'));
    }
  }

  Future<void> _onLoadRecipesWithMaxMissing(
    LoadRecipesWithMaxMissing event,
    Emitter<RecipeState> emit,
  ) async {
    try {
      emit(RecipeLoading());
      final recipes = await recipeRepository.getRecipesWithMaxMissing(
        event.userId,
        event.maxMissing,
      );
      emit(RecipeLoaded(
        recipes: recipes,
        filterType: 'max_missing',
        maxMissing: event.maxMissing,
      ));
    } catch (e) {
      emit(RecipeError('Failed to load recipes: $e'));
    }
  }

  Future<void> _onLoadSuggestedIngredients(
    LoadSuggestedIngredients event,
    Emitter<RecipeState> emit,
  ) async {
    try {
      emit(RecipeLoading());
      final suggestions = await recipeRepository.getSuggestedIngredients(
        event.userId,
        limit: event.limit,
      );
      emit(SuggestedIngredientsLoaded(suggestions));
    } catch (e) {
      emit(RecipeError('Failed to load suggestions: $e'));
    }
  }
}