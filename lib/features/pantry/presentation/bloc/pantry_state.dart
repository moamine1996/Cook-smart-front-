// pantry_state.dart
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user_ingredient.dart';

abstract class PantryState extends Equatable {
  const PantryState();

  @override
  List<Object?> get props => [];
}

class PantryInitial extends PantryState {
  const PantryInitial();
}

class PantryLoading extends PantryState {
  const PantryLoading();
}

class PantryLoaded extends PantryState {
  final List<UserIngredient> ingredients;
  final String filter;
  final String searchQuery;
  final bool isGridView;

  const PantryLoaded({
    required this.ingredients,
    this.filter = 'all',
    this.searchQuery = '',
    this.isGridView = false,
  });

  // Computed properties
  int get totalCount => ingredients.length;
  
  int get expiringSoonCount => 
    ingredients.where((i) => i.isExpiringSoon && !i.isExpired).length;
  
  int get expiredCount => 
    ingredients.where((i) => i.isExpired).length;

  List<UserIngredient> get filteredIngredients {
    List<UserIngredient> filtered;
    
    switch (filter) {
      case 'expiring':
        filtered = ingredients.where((i) => i.isExpiringSoon && !i.isExpired).toList();
        break;
      case 'expired':
        filtered = ingredients.where((i) => i.isExpired).toList();
        break;
      case 'fridge':
        filtered = ingredients.where((i) => 
          i.location?.toLowerCase().contains('fridge') == true).toList();
        break;
      case 'pantry':
        filtered = ingredients.where((i) => 
          i.location?.toLowerCase().contains('pantry') == true).toList();
        break;
      case 'freezer':
        filtered = ingredients.where((i) => 
          i.location?.toLowerCase().contains('freezer') == true).toList();
        break;
      default:
        filtered = ingredients;
    }

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((i) => 
        i.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
        (i.location ?? '').toLowerCase().contains(searchQuery.toLowerCase())
      ).toList();
    }

    return filtered;
  }

  PantryLoaded copyWith({
    List<UserIngredient>? ingredients,
    String? filter,
    String? searchQuery,
    bool? isGridView,
  }) {
    return PantryLoaded(
      ingredients: ingredients ?? this.ingredients,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      isGridView: isGridView ?? this.isGridView,
    );
  }

  @override
  List<Object?> get props => [ingredients, filter, searchQuery, isGridView];
}

class PantryError extends PantryState {
  final String message;

  const PantryError(this.message);

  @override
  List<Object?> get props => [message];
}

class IngredientAdded extends PantryState {
  final String ingredientName;

  const IngredientAdded(this.ingredientName);

  @override
  List<Object?> get props => [ingredientName];
}

class IngredientUpdated extends PantryState {
  const IngredientUpdated();
}

class IngredientDeleted extends PantryState {
  const IngredientDeleted();
}

class IngredientConsumed extends PantryState {
  final String ingredientName;

  const IngredientConsumed(this.ingredientName);

  @override
  List<Object?> get props => [ingredientName];
}

class BarcodeScanResult extends PantryState {
  final IngredientScanResponse result;

  const BarcodeScanResult(this.result);

  @override
  List<Object?> get props => [result];
}

class ImageScanResult extends PantryState {
  final List<IngredientScanResponse> results;

  const ImageScanResult(this.results);

  @override
  List<Object?> get props => [results];
}

class ScanningInProgress extends PantryState {
  const ScanningInProgress();
}

// Add these states to pantry_state.dart
class RecipeSuggestionsLoading extends PantryState {
  const RecipeSuggestionsLoading();
}

class RecipeSuggestionsLoaded extends PantryState {
  final List<HybridRecipe> recipes;
  final String filterType;
  final int? maxMissing;

  const RecipeSuggestionsLoaded({
    required this.recipes,
    this.filterType = 'all',
    this.maxMissing,
  });

  @override
  List<Object?> get props => [recipes, filterType, maxMissing];
}

class RecipeSuggestionsError extends PantryState {
  final String message;

  const RecipeSuggestionsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SuggestedIngredientsLoaded extends PantryState {
  final List<String> suggestedIngredients;

  const SuggestedIngredientsLoaded(this.suggestedIngredients);

  @override
  List<Object?> get props => [suggestedIngredients];
}