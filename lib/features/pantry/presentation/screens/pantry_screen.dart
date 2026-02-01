// pantry_screen.dart (REFACTORED)
import 'package:cook_smart/features/auth/domain/entities/user.dart';
import 'package:cook_smart/features/pantry/data/models/ingredient_scan_response.dart';
import 'package:cook_smart/features/pantry/domain/repositories/RecipeRepository.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc_impl.dart';
import 'package:cook_smart/features/pantry/presentation/screens/barcode_scanner_screen.dart';
import 'package:cook_smart/features/pantry/presentation/screens/recipe_suggestions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/user_ingredient.dart';
import '../bloc/pantry_bloc.dart';
import '../bloc/pantry_event.dart';
import '../bloc/pantry_state.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/stats_overview.dart';
import '../widgets/filter_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/ingredient_card.dart';
import '../widgets/ingredient_grid_card.dart';
import 'package:badges/badges.dart' as badges;

class PantryScreen extends StatefulWidget {
  final User user;

  const PantryScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  bool _isSearching = false;
  PantryLoaded? lastLoadedState; 
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    context.read<PantryBloc>().add(
      LoadIngredientsEvent(widget.user.id!),
    );
  }



  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }


  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: _buildAppBar(),
    body: BlocConsumer<PantryBloc, PantryState>(
      listener: _handleStateChanges,
      builder: (context, state) {
        // Store the loaded state when we get it
        if (state is PantryLoaded) {
          lastLoadedState = state;
        }
        
        if (state is PantryLoading) {
          return const LoadingShimmer();
        }
        
        if (state is PantryLoaded) {
          return _buildLoadedContent(state);
        }
        
        if (state is PantryError) {
          return _buildErrorState(state.message);
        }
        
        if (state is ScanningInProgress) {
          if (lastLoadedState != null) {
            return Stack(
              children: [
                _buildLoadedContent(lastLoadedState!),
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        }

        if (state is BarcodeScanResult) {
          return Stack(
            children: [
              if (lastLoadedState != null) 
                _buildLoadedContent(lastLoadedState!),
            ],
          );
        }
        
        return const Center(child: Text('Initialize pantry'));
      },
    ),
    floatingActionButton: _buildFloatingActionButtons(),
  );
}
  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false, 
      title: _isSearching ? _buildSearchField() : _buildAppTitle(),
      centerTitle: false,
      backgroundColor: Colors.white,
      elevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      actions: _buildAppBarActions(),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: 'Search ingredients...',
        border: InputBorder.none,
        hintStyle: TextStyle(color: Color.fromRGBO(21, 16, 65, 1).withValues(alpha: 0.5)),
        suffixIcon: IconButton(
          icon: const Icon(Icons.close, color: Color.fromRGBO(21, 16, 65, 1)),
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
            });
            context.read<PantryBloc>().add(const SearchIngredientsEvent(''));
          },
        ),
      ),
      style: const TextStyle(color: Color.fromRGBO(21, 16, 65, 1)),
      cursorColor: Color.fromRGBO(21, 16, 65, 1),
      onChanged: (value) {
        context.read<PantryBloc>().add(SearchIngredientsEvent(value));
      },
    );
  }

  Widget _buildAppTitle() {
    final username = widget.user.username.isNotEmpty 
      ? widget.user.username[0].toUpperCase() + widget.user.username.substring(1).toLowerCase()
      : 'Chef';
    return Container(
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          const Icon(Icons.restaurant_menu, color: Colors.deepOrange, size: 28),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.deepOrange, Colors.deepOrange],
            ).createShader(bounds),
            child: Text(
              'Hello, Chef $username',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 4.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      if (!_isSearching)
        BlocBuilder<PantryBloc, PantryState>(
          builder: (context, state) {
            if (state is PantryLoaded) {
              return IconButton(
                icon: badges.Badge(
                  badgeContent: Text(
                    state.expiringSoonCount.toString(),
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  showBadge: state.expiringSoonCount > 0,
                  badgeStyle: const badges.BadgeStyle(badgeColor: Color.fromRGBO(21, 16, 65, 1)),
                  child: const Icon(Icons.notifications_active_outlined, 
                    color: Color.fromRGBO(21, 16, 65, 1)),
                ),
                onPressed: () {
                  context.read<PantryBloc>().add(const FilterIngredientsEvent('expiring'));
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      BlocBuilder<PantryBloc, PantryState>(
        builder: (context, state) {
          if (state is PantryLoaded) {
            return IconButton(
              icon: Icon(
                state.isGridView ? Icons.list : Icons.grid_view,
                color:  Color.fromRGBO(21, 16, 65, 1),
              ),
              onPressed: () {
                context.read<PantryBloc>().add(const ToggleViewModeEvent());
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      IconButton(
        icon: const Icon(Icons.search, color: Color.fromRGBO(21, 16, 65, 1)),
        onPressed: () => setState(() => _isSearching = true),
      ),
      _buildFilterMenu(),
    ];
  }

  Widget _buildFilterMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.filter_list_rounded, 
        color: Color.fromRGBO(21, 16, 65, 1)),
      onSelected: (value) {
        context.read<PantryBloc>().add(FilterIngredientsEvent(value));
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'all',
          child: Row(
            children: [
              Icon(Icons.all_inclusive, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('All Ingredients'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'expiring',
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('Expiring Soon'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'expired',
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('Expired'),
            ],
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'fridge',
          child: Row(
            children: [
              Icon(Icons.kitchen, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('Fridge'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'pantry',
          child: Row(
            children: [
              Icon(Icons.shelves, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('Pantry'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'freezer',
          child: Row(
            children: [
              Icon(Icons.ac_unit, color: Color.fromRGBO(21, 16, 65, 1)),
              SizedBox(width: 8),
              Text('Freezer'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadedContent(PantryLoaded state) {
  return Column(
    children: [
      StatsOverview(
        totalCount: state.totalCount,
        expiringSoonCount: state.expiringSoonCount,
        expiredCount: state.expiredCount,
      ),
      FilterChips(
        currentFilter: state.filter,
        onFilterSelected: (filter) {
          context.read<PantryBloc>().add(FilterIngredientsEvent(filter));
        },
      ),
      Expanded(
        child: state.filteredIngredients.isEmpty
            ? EmptyState(
                onAddPressed: _showAddDialog,
                onScanPressed: _showScanOptions,
              )
            : RefreshIndicator(
                onRefresh: () async {
                  context.read<PantryBloc>().add(LoadIngredientsEvent(widget.user.id!));
                },
                child: state.isGridView
                    ? _buildGridView(state.filteredIngredients)
                    : _buildListView(state.filteredIngredients),
              ),
      ),
    ],
  );
}


  Widget _buildListView(List<UserIngredient> ingredients) {
    return ListView.builder(
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        return IngredientCard(
          ingredient: ingredients[index],
          onTap: () => _showIngredientDetails(ingredients[index]),
          onEdit: () => _showEditDialog(ingredients[index]),
          onDelete: () => _deleteIngredient(ingredients[index]),
          onConsume: () => _consumeIngredient(ingredients[index]),
        );
      },
    );
  }

  Widget _buildGridView(List<UserIngredient> ingredients) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      padding: const EdgeInsets.all(16),
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        return IngredientGridCard(
          ingredient: ingredients[index],
          onTap: () => _showIngredientDetails(ingredients[index]),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<PantryBloc>().add(LoadIngredientsEvent(widget.user.id!));
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }


  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'scan',
          onPressed: _showScanOptions,
          backgroundColor: Color.fromRGBO(21, 16, 65, 1),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.qr_code_scanner, color: Colors.white),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: FloatingActionButton(
            heroTag: 'recipe_fab',
            onPressed: () {
              // Get RecipeRepository from the current context (PantryScreen has it)
              final recipeRepository = Provider.of<RecipeRepository>(context, listen: false);
              
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BlocProvider(
                    create: (context) => RecipeBloc(
                      recipeRepository: recipeRepository,
                    ),
                    child: RecipeSuggestionsScreen(
                      userId: widget.user.id!,
                    ),
                  ),
                ),
              );
            },
            backgroundColor: Colors.deepOrange,
            child: const Icon(Icons.restaurant_menu, color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: 'add',
          onPressed: _showAddDialog,
          backgroundColor: Color.fromRGBO(21, 16, 65, 1),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        // Recipe suggestion FAB
        
      ],
    );
  }

  void _handleStateChanges(BuildContext context, PantryState state) {
    if (state is IngredientAdded) {
      _showSuccessMessage('${state.ingredientName} added to pantry');

    } else if (state is IngredientUpdated) {
      _showSuccessMessage('Ingredient updated successfully');

    } else if (state is IngredientDeleted) {
      _showSuccessMessage('Ingredient deleted');

    } else if (state is IngredientConsumed) {
      _showSuccessMessage('${state.ingredientName} marked as used');

    } else if (state is PantryError) {
      _showErrorMessage(state.message);

    } else if (state is BarcodeScanResult) {
      _showSuccessMessage('${state.result.name} added to pantry');
    } else if (state is ImageScanResult) {
      _showImageRecognitionResults(state.results);
    }
  }


  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Dialog and action methods
  void _showScanOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              // child: Text(
              //   'Options',
              //   style: Theme.of(context).textTheme.titleLarge?.copyWith(
              //     color: const Color.fromRGBO(21, 16, 65, 1),
              //   ) ?? const TextStyle(color: Color.fromRGBO(21, 16, 65, 1)),
              // ),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                child: Icon(Icons.qr_code_scanner, color: Colors.white),
              ),
              title: const Text('Scan Barcode'),
              subtitle: const Text('Quickly add items using barcode'),
              onTap: () {
                Navigator.pop(context);
                _scanBarcode();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                child: Icon(Icons.camera_alt, color: Colors.white),
              ),
              title: const Text('Take Photo'),
              subtitle: const Text('Recognize ingredients from photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                child: Icon(Icons.photo_library, color: Colors.white),
              ),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select photo from your gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                child: Icon(Icons.edit, color: Colors.white),
              ),
              title: const Text('Manual Entry'),
              subtitle: const Text('Add ingredient details manually'),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog() {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final unitController = TextEditingController();
    final locationController = TextEditingController();
    final notesController = TextEditingController();
    final pantryBloc = BlocProvider.of<PantryBloc>(context);
    DateTime? expiryDate;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'Add Ingredient',
            style: const TextStyle(
              color: Color.fromRGBO(21, 16, 65, 1),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.food_bank),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: Icon(Icons.scale),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          prefixIcon: Icon(Icons.format_size),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items: ['Fridge', 'Pantry', 'Freezer', 'Other']
                      .map((location) => DropdownMenuItem(
                            value: location,
                            child: Text(location),
                          ))
                      .toList(),
                  onChanged: (value) => locationController.text = value ?? '',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(
                    expiryDate == null
                        ? 'Select Expiry Date'
                        : 'Expires: ${expiryDate.toString().split(' ')[0]}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => expiryDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel', style: TextStyle(color: Color.fromRGBO(21, 16, 65, 1))),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  // Use pantryBloc directly instead of context.read
                  pantryBloc.add(AddIngredientEvent(
                    userId: widget.user.id!,
                    name: nameController.text,
                    quantity: double.tryParse(quantityController.text),
                    unit: unitController.text.isNotEmpty ? unitController.text : null,
                    expiryDate: expiryDate,
                    location: locationController.text.isNotEmpty 
                        ? locationController.text 
                        : null,
                    notes: notesController.text.isNotEmpty 
                        ? notesController.text 
                        : null,
                  ));
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Color.fromRGBO(21, 16, 65, 1)),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(UserIngredient ingredient) {
    final nameController = TextEditingController(text: ingredient.name);
    final quantityController = TextEditingController(text: ingredient.quantity?.toString());
    final unitController = TextEditingController(text: ingredient.unit);
    final locationController = TextEditingController(text: ingredient.location);
    final notesController = TextEditingController(text: ingredient.notes);
    DateTime? expiryDate = ingredient.expiryDate;
    final pantryBloc = BlocProvider.of<PantryBloc>(context);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Ingredient'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.food_bank),
                  ),
                  enabled: false, // Name shouldn't be editable
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(labelText: 'Quantity'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: unitController,
                        decoration: const InputDecoration(labelText: 'Unit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items: ['Fridge', 'Pantry', 'Freezer', 'Other']
                      .map((location) => DropdownMenuItem(
                            value: location,
                            child: Text(location),
                          ))
                      .toList(),
                  onChanged: (value) => locationController.text = value ?? '',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                ListTile(
                  title: Text(expiryDate == null
                      ? 'Select Expiry Date'
                      : 'Expires: ${expiryDate.toString().split(' ')[0]}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: expiryDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => expiryDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel', style: TextStyle(color: Color.fromRGBO(21, 16, 65, 1))),
            ),
            ElevatedButton(
               onPressed: () {
                if (nameController.text.isNotEmpty) {
                  // Use pantryBloc directly instead of context.read
                  pantryBloc.add(UpdateIngredientEvent(
                    userId: widget.user.id!,
                    ingredientId: ingredient.ingredientId,
                    quantity: double.tryParse(quantityController.text),
                    unit: unitController.text.isNotEmpty ? unitController.text : null,
                    expiryDate: expiryDate,
                    location: locationController.text.isNotEmpty 
                        ? locationController.text 
                        : null,
                    notes: notesController.text.isNotEmpty 
                        ? notesController.text 
                        : null,
                  ));
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Color.fromRGBO(21, 16, 65, 1)),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

    void _showIngredientDetails(UserIngredient ingredient) {
    final categoryColor = _getCategoryColor(ingredient.location);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(top: 60), // Creates overlap effect
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with gradient
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        categoryColor,
                        categoryColor.withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background pattern
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Opacity(
                          opacity: 0.1,
                          child: Icon(
                            _getLocationIcon(ingredient.location),
                            size: 100,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // Content
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 30,
                              child: Text(
                                ingredient.name[0].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 28,
                                  color: categoryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ingredient.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (ingredient.quantity != null)
                              Text(
                                '${ingredient.quantity} ${ingredient.unit ?? ''}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Close button
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getExpiryColor(ingredient.expiryDate).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getExpiryColor(ingredient.expiryDate).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _getExpiryColor(ingredient.expiryDate),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getExpiryIcon(ingredient.expiryDate),
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getExpiryStatus(ingredient.expiryDate),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _getExpiryColor(ingredient.expiryDate),
                                    ),
                                  ),
                                  Text(
                                    _formatExpiry(ingredient.expiryDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Details cards
                      Text(
                        'Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: categoryColor,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildDetailChip(
                            icon: Icons.kitchen,
                            label: ingredient.location ?? 'Not specified',
                            color: categoryColor,
                          ),
                          if (ingredient.quantity != null)
                            _buildDetailChip(
                              icon: Icons.scale,
                              label: '${ingredient.quantity} ${ingredient.unit ?? ''}',
                              color: categoryColor,
                            ),
                          if (ingredient.expiryDate != null)
                            _buildDetailChip(
                              icon: Icons.calendar_today,
                              label: 'Expires ${_formatExpiry(ingredient.expiryDate!)}',
                              color: categoryColor,
                            ),
                        ],
                      ),
                      
                      if (ingredient.notes != null && ingredient.notes!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            Text(
                              'Notes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: categoryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                ingredient.notes!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      
                      const SizedBox(height: 32),
                      
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                _showEditDialog(ingredient);
                              },
                              icon: Icon(Icons.edit, color: categoryColor),
                              label: Text(
                                'Edit',
                                style: TextStyle(color: categoryColor),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(color: categoryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteIngredient(ingredient);
                              },
                              icon: Icon(Icons.delete, color: categoryColor),
                              label: Text('Delete', style: TextStyle(color: categoryColor)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(color: categoryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Quick action: Mark as consumed
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _consumeIngredient(ingredient);
                          },
                          icon: const Icon(Icons.check_circle, color: Colors.white),
                          label: const Text('Mark as Consumed', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: categoryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper methods
  Widget _buildDetailChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getExpiryColor(DateTime? expiryDate) {
    if (expiryDate == null) return Colors.grey;
    final now = DateTime.now();
    if (expiryDate.isBefore(now)) return Colors.red;
    if (expiryDate.isBefore(now.add(const Duration(days: 3)))) return Colors.orange;
    if (expiryDate.isBefore(now.add(const Duration(days: 7)))) return Colors.amber;
    return Colors.green;
  }

  String _getExpiryStatus(DateTime? expiryDate) {
    if (expiryDate == null) return 'No expiry date';
    final now = DateTime.now();
    if (expiryDate.isBefore(now)) return 'Expired';
    if (expiryDate.isBefore(now.add(const Duration(days: 3)))) return 'Expiring soon';
    if (expiryDate.isBefore(now.add(const Duration(days: 7)))) return 'Expires in a week';
    return 'Fresh';
  }

  IconData _getExpiryIcon(DateTime? expiryDate) {
    if (expiryDate == null) return Icons.calendar_today;
    final now = DateTime.now();
    if (expiryDate.isBefore(now)) return Icons.error;
    if (expiryDate.isBefore(now.add(const Duration(days: 7)))) return Icons.warning;
    return Icons.check_circle;
  }

  IconData _getLocationIcon(String? location) {
    switch (location?.toLowerCase()) {
      case 'fridge':
        return Icons.kitchen;
      case 'pantry':
        return Icons.shelves;
      case 'freezer':
        return Icons.ac_unit;
      default:
        return Icons.location_on;
    }
  }


  Future<void> _deleteIngredient(UserIngredient ingredient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Ingredient'),
        content: Text('Remove ${ingredient.name} from pantry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      context.read<PantryBloc>().add(DeleteIngredientEvent(
            userId: widget.user.id!,
            ingredientId: ingredient.id,
          ));
    }
  }

  void _consumeIngredient(UserIngredient ingredient) {
    context.read<PantryBloc>().add(ConsumeIngredientEvent(
          userId: widget.user.id!,
          ingredientId: ingredient.id,
        ));
  }

  Future<void> _scanBarcode() async {
    final pantryBloc = context.read<PantryBloc>();
    
    // Wait for the barcode scanner to complete
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => BarcodeScannerScreen(
          onBarcodeDetected: (barcode) {
            // Immediately process the barcode
            pantryBloc.add(ScanBarcodeEvent(
              userId: widget.user.id!,
              barcode: barcode,
            ));
            return barcode; // Return the barcode value
          }, userId: widget.user.id!,
        ),
      ),
    );
    
    // Handle the result if needed
    if (result != null) {
      // You can add additional logic here if needed
    }
  }



  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      context.read<PantryBloc>().add(ScanImageEvent(
            userId: widget.user.id!,
            image: image,
          ));
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      context.read<PantryBloc>().add(ScanImageEvent(
            userId: widget.user.id!,
            image: image,
          ));
    }
  }

  void _showImageRecognitionResults(List<IngredientScanResponse> results) {
    // Implementation for image recognition results
    // You can show a dialog with all recognized ingredients
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recognized Ingredients'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: results.map((result) {
              // Map your scan results to widgets
              return ListTile(
                title: Text(result.toString()),
                // Add more details based on your IngredientScanResponse structure
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String? location) {
  if (location == null) return Colors.grey;
  
  final baseColor = const Color.fromRGBO(21, 16, 65, 1); // #151041
  
  switch (location.toLowerCase()) {
    case 'fridge':
      return baseColor; // Original dark blue-purple
    case 'pantry':
      return Color.fromRGBO(64, 59, 115, 1); // #403B73 (40% lighter)
    case 'freezer':
      return Color.fromRGBO(107, 103, 156, 1); // #6B679C (60% lighter)
    default:
      return Color.fromRGBO(146, 143, 187, 1); // #9693BC (80% lighter)
  }
}

  String _formatExpiry(DateTime? date) {
    if (date == null) return 'No expiry';

    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference < 0) {
      return '${difference.abs()} days ago';
    } else if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference <= 7) {
      return '$difference days';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}