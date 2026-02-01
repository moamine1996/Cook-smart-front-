// pantry_event.dart
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class PantryEvent extends Equatable {
  const PantryEvent();

  @override
  List<Object?> get props => [];
}

class LoadIngredientsEvent extends PantryEvent {
  final int userId;

  const LoadIngredientsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddIngredientEvent extends PantryEvent {
  final int userId;
  final String name;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate;
  final String? location;
  final String? notes;

  const AddIngredientEvent({
    required this.userId,
    required this.name,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
  });

  @override
  List<Object?> get props => [userId, name, quantity, unit, expiryDate, location, notes];
}

class UpdateIngredientEvent extends PantryEvent {
  final int userId;
  final int ingredientId;
  final double? quantity;
  final String? unit;
  final DateTime? expiryDate;
  final String? location;
  final String? notes;

  const UpdateIngredientEvent({
    required this.userId,
    required this.ingredientId,
    this.quantity,
    this.unit,
    this.expiryDate,
    this.location,
    this.notes,
  });

  @override
  List<Object?> get props => [userId, ingredientId, quantity, unit, expiryDate, location, notes];
}

class DeleteIngredientEvent extends PantryEvent {
  final int userId;
  final int ingredientId;

  const DeleteIngredientEvent({
    required this.userId,
    required this.ingredientId,
  });

  @override
  List<Object?> get props => [userId, ingredientId];
}

class ScanBarcodeEvent extends PantryEvent {
  final int userId;
  final String barcode;

  const ScanBarcodeEvent({
    required this.userId,
    required this.barcode,
  });

  @override
  List<Object?> get props => [userId, barcode];
}

class ScanImageEvent extends PantryEvent {
  final int userId;
  final XFile image;

  const ScanImageEvent({
    required this.userId,
    required this.image,
  });

  @override
  List<Object?> get props => [userId, image];
}

class FilterIngredientsEvent extends PantryEvent {
  final String filter;

  const FilterIngredientsEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class SearchIngredientsEvent extends PantryEvent {
  final String query;

  const SearchIngredientsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ToggleViewModeEvent extends PantryEvent {
  const ToggleViewModeEvent();
}

class ConsumeIngredientEvent extends PantryEvent {
  final int userId;
  final int ingredientId;

  const ConsumeIngredientEvent({
    required this.userId,
    required this.ingredientId,
  });

  @override
  List<Object?> get props => [userId, ingredientId];


}


// Add these events to pantry_event.dart
class LoadRecipeSuggestionsEvent extends PantryEvent {
  final int userId;
  final String? categoryFilter;

  const LoadRecipeSuggestionsEvent(this.userId, {this.categoryFilter});

  @override
  List<Object?> get props => [userId, categoryFilter];
}

class LoadExactMatchRecipesEvent extends PantryEvent {
  final int userId;

  const LoadExactMatchRecipesEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoadRecipesWithMaxMissingEvent extends PantryEvent {
  final int userId;
  final int maxMissing;

  const LoadRecipesWithMaxMissingEvent(this.userId, this.maxMissing);

  @override
  List<Object?> get props => [userId, maxMissing];
}

class LoadSuggestedIngredientsEvent extends PantryEvent {
  final int userId;
  final int limit;

  const LoadSuggestedIngredientsEvent(this.userId, {this.limit = 10});

  @override
  List<Object?> get props => [userId, limit];
}

