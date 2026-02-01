// pantry_bloc.dart
import 'package:cook_smart/features/pantry/domain/entities/user_ingredient.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_user_ingredients.dart';
import '../../domain/usecases/add_ingredient.dart';
import '../../domain/usecases/update_ingredient.dart';
import '../../domain/usecases/delete_ingredient.dart';
import '../../domain/usecases/scan_barcode.dart';
import '../../domain/usecases/scan_image.dart';
import 'pantry_event.dart';
import 'pantry_state.dart';

class PantryBloc extends Bloc<PantryEvent, PantryState> {
  final GetUserIngredients getUserIngredients;
  final AddIngredient addIngredient;
  final UpdateIngredient updateIngredient;
  final DeleteIngredient deleteIngredient;
  final ScanBarcode scanBarcode;
  final ScanImage scanImage;

  // Store the current loaded state for filter/search operations
  List<UserIngredient> _currentIngredients = [];
  String _currentFilter = 'all';
  String _currentSearchQuery = '';
  bool _currentIsGridView = false;

  PantryBloc({
    required this.getUserIngredients,
    required this.addIngredient,
    required this.updateIngredient,
    required this.deleteIngredient,
    required this.scanBarcode,
    required this.scanImage,
  }) : super(const PantryInitial()) {
    on<LoadIngredientsEvent>(_onLoadIngredients);
    on<AddIngredientEvent>(_onAddIngredient);
    on<UpdateIngredientEvent>(_onUpdateIngredient);
    on<DeleteIngredientEvent>(_onDeleteIngredient);
    on<ConsumeIngredientEvent>(_onConsumeIngredient);
    on<ScanBarcodeEvent>(_onScanBarcode);
    on<ScanImageEvent>(_onScanImage);
    on<FilterIngredientsEvent>(_onFilterIngredients);
    on<SearchIngredientsEvent>(_onSearchIngredients);
    on<ToggleViewModeEvent>(_onToggleViewMode);
  }

  Future<void> _onLoadIngredients(
    LoadIngredientsEvent event,
    Emitter<PantryState> emit,
  ) async {
    emit(const PantryLoading());
    
    final result = await getUserIngredients(GetUserIngredientsParams(userId: event.userId));
    
    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (ingredients) {
        _currentIngredients = ingredients;
        emit(PantryLoaded(
          ingredients: _currentIngredients,
          filter: _currentFilter,
          searchQuery: _currentSearchQuery,
          isGridView: _currentIsGridView,
        ));
      },
    );
  }

  Future<void> _onAddIngredient(
    AddIngredientEvent event,
    Emitter<PantryState> emit,
  ) async {
    final result = await addIngredient(AddIngredientParams(
      userId: event.userId,
      name: event.name,
      quantity: event.quantity,
      unit: event.unit,
      expiryDate: event.expiryDate,
      location: event.location,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (_) {
        emit(IngredientAdded(event.name));
        // Reload ingredients
        add(LoadIngredientsEvent(event.userId));
      },
    );
  }

  Future<void> _onUpdateIngredient(
    UpdateIngredientEvent event,
    Emitter<PantryState> emit,
  ) async {
    final result = await updateIngredient(UpdateIngredientParams(
      userId: event.userId,
      ingredientId: event.ingredientId,
      quantity: event.quantity,
      unit: event.unit,
      expiryDate: event.expiryDate,
      location: event.location,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (_) {
        emit(const IngredientUpdated());
        // Reload ingredients
        add(LoadIngredientsEvent(event.userId));
      },
    );
  }

  Future<void> _onDeleteIngredient(
    DeleteIngredientEvent event,
    Emitter<PantryState> emit,
  ) async {
    final result = await deleteIngredient(DeleteIngredientParams(
      userId: event.userId,
      ingredientId: event.ingredientId,
    ));

    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (_) {
        emit(const IngredientDeleted());
        // Reload ingredients
        add(LoadIngredientsEvent(event.userId));
      },
    );
  }

  Future<void> _onConsumeIngredient(
    ConsumeIngredientEvent event,
    Emitter<PantryState> emit,
  ) async {
    // Find ingredient name before deletion for the success message
    String ingredientName = '';
    if (state is PantryLoaded) {
      final loadedState = state as PantryLoaded;
      final ingredient = loadedState.ingredients.firstWhere(
        (i) => i.id == event.ingredientId,
        orElse: () => loadedState.ingredients.first,
      );
      ingredientName = ingredient.name;
    }

    final result = await deleteIngredient(DeleteIngredientParams(
      userId: event.userId,
      ingredientId: event.ingredientId,
    ));

    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (_) {
        emit(IngredientConsumed(ingredientName));
        // Reload ingredients
        add(LoadIngredientsEvent(event.userId));
      },
    );
  }

  Future<void> _onScanBarcode(
  ScanBarcodeEvent event,
  Emitter<PantryState> emit,
) async {
  try {
    emit(const ScanningInProgress());
    
    final result = await scanBarcode(ScanBarcodeParams(
      userId: event.userId,
      barcode: event.barcode,
    ));

    result.fold(
      (failure) {
        emit(PantryError('Scan failed: ${failure.message}'));
        add(LoadIngredientsEvent(event.userId));
      },
      (scanResult) {
        emit(BarcodeScanResult(scanResult));
        add(LoadIngredientsEvent(event.userId));
      },
    );
  } catch (e) {
    emit(PantryError('Scan error: $e'));
    add(LoadIngredientsEvent(event.userId));
  }
}

  Future<void> _onScanImage(
    ScanImageEvent event,
    Emitter<PantryState> emit,
  ) async {
    emit(const ScanningInProgress());
    
    final result = await scanImage(ScanImageParams(
      userId: event.userId,
      image: event.image,
    ));

    result.fold(
      (failure) => emit(PantryError(failure.message)),
      (scanResults) => emit(ImageScanResult(scanResults)),
    );
  }

  void _onFilterIngredients(
    FilterIngredientsEvent event,
    Emitter<PantryState> emit,
  ) {
    if (state is PantryLoaded) {
      final currentState = state as PantryLoaded;
      _currentFilter = event.filter;
      emit(currentState.copyWith(filter: event.filter));
    }
  }

  void _onSearchIngredients(
    SearchIngredientsEvent event,
    Emitter<PantryState> emit,
  ) {
    if (state is PantryLoaded) {
      final currentState = state as PantryLoaded;
      _currentSearchQuery = event.query;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  void _onToggleViewMode(
    ToggleViewModeEvent event,
    Emitter<PantryState> emit,
  ) {
    if (state is PantryLoaded) {
      final currentState = state as PantryLoaded;
      _currentIsGridView = !currentState.isGridView;
      emit(currentState.copyWith(isGridView: !currentState.isGridView));
    }
  }
}