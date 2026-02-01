// presentation/screens/recipe_suggestions_screen.dart
import 'package:cook_smart/features/pantry/domain/repositories/RecipeRepository.dart';
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc_impl.dart';
import 'package:cook_smart/features/pantry/presentation/screens/recipe_details_bottom_sheet.dart';
import 'package:cook_smart/features/pantry/presentation/screens/suggested_ingredients_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeSuggestionsScreen extends StatefulWidget {
  final int userId;

  const RecipeSuggestionsScreen({super.key, required this.userId});

  @override
  State<RecipeSuggestionsScreen> createState() => _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  String _selectedCategory = '';
  int _maxMissingIngredients = 2;
  String _filterType = 'all'; // 'all', 'exact', 'max_missing'

  final List<String> categories = [
    '',
    'breakfast',
    'lunch',
    'dinner',
    'snack',
    'dessert',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.deepOrange, Colors.deepOrange],
          ).createShader(bounds),
          child: Text(
            'Recipe Ideas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 4.0,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Section
          _buildFilterSection(),
          
          // Recipe List
          Expanded(
            child: BlocConsumer<RecipeBloc, RecipeState>(
              listener: (context, state) {
                if (state is RecipeError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              builder: (context, state) {
                if (state is RecipeLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (state is RecipeLoaded) {
                  if (state.recipes.isEmpty) {
                    return _buildEmptyState();
                  }
                  return _buildRecipeList(state.recipes);
                }
                
                if (state is RecipeError) {
                  return Center(child: Text(state.message));
                }
                
                return _buildInitialState();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadRecipes,
        icon: const Icon(Icons.food_bank_outlined),
        label: const Text('Find Recipes'),
        backgroundColor: Colors.deepOrange,
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Text(
            //   'Find Recipes',
            //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            // ),
            const SizedBox(height: 8),
            
            // Category Filter
            DropdownButtonFormField<String>(
              borderRadius: BorderRadius.circular(8),
              focusColor: Color.fromRGBO(21, 16, 65, 1),
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Meal Type',
                labelStyle: TextStyle(
                  color: Color.fromRGBO(21, 16, 65, 1), // Your primary color
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('All Categories'),
                ),
                ...categories.where((cat) => cat.isNotEmpty).map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.capitalize()),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value ?? '';
                });
              },
            ),
            
            const SizedBox(height: 12),
            
            // Recipe Type Filter
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    selectedColor : Colors.deepOrange,
                    label: const Text('All Recipes', style: TextStyle(color: Colors.white)),
                    backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                    selected: _filterType == 'all',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = selected ? 'all' : _filterType;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: FilterChip(
                    selectedColor : Colors.deepOrange,
                    backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                    label: const Text('Exact Match', style: TextStyle(color: Colors.white)),
                    selected: _filterType == 'exact',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = selected ? 'exact' : _filterType;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: FilterChip(
                    selectedColor : Colors.deepOrange,
                    backgroundColor: Color.fromRGBO(21, 16, 65, 1),
                    label: Text('Missing ≤ $_maxMissingIngredients', style: const TextStyle(color: Colors.white)),
                    selected: _filterType == 'max_missing',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = selected ? 'max_missing' : _filterType;
                      });
                    },
                  ),
                ),
              ],
            ),
            
            if (_filterType == 'max_missing') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Max missing ingredients:'),
                  Expanded(
                    child: Slider(
                      value: _maxMissingIngredients.toDouble(),
                      min: 0,
                      max: 10,
                      divisions: 10,
                      label: _maxMissingIngredients.toString(),
                      onChanged: (value) {
                        setState(() {
                          _maxMissingIngredients = value.toInt();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeList(List<HybridRecipe> recipes) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return _buildRecipeCard(recipe);
      },
    );
  }

  Widget _buildRecipeCard(HybridRecipe hybridRecipe) {
    final recipe = hybridRecipe.recipe;
    final matchPercentage = (hybridRecipe.matchPercentage * 100).toInt();
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: InkWell(
        onTap: () {
          _showRecipeDetails(hybridRecipe);
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recipe Image
              if (recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty)
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(recipe.imageUrl!),
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: const Icon(Icons.restaurant_menu, size: 40, color: Colors.grey),
                ),
              
              const SizedBox(width: 12),
              
              // Recipe Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Match Percentage
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getMatchColor(matchPercentage),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$matchPercentage% Match',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (recipe.totalTime > 0)
                          Row(
                            children: [
                              const Icon(Icons.timer, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                '${recipe.totalTime} min',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Missing Ingredients
                    if (hybridRecipe.missingIngredients.isNotEmpty)
                      Text(
                        'Missing: ${hybridRecipe.missingIngredients.take(3).join(', ')}${hybridRecipe.missingIngredients.length > 3 ? '...' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    
                    // Recipe Info
                    if (recipe.category != null || recipe.servings != null)
                      Text(
                        [
                          if (recipe.category != null) recipe.category!.capitalize(),
                          if (recipe.servings != null) '${recipe.servings} servings',
                        ].join(' • '),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No recipes found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            _filterType == 'exact' 
              ? 'Try adding more ingredients to your pantry'
              : 'Try adjusting your filters',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BlocProvider(
                    create: (context) => RecipeBloc(
                      recipeRepository: context.read<RecipeRepository>(),
                    ),
                    child: SuggestedIngredientsScreen(
                      userId: widget.userId,
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.lightbulb),
            label: const Text('See Ingredient Suggestions'),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, size: 64, color: Colors.deepOrange),
          const SizedBox(height: 16),
          const Text(
            'Get Recipe Ideas',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Find delicious recipes based on what\'s in your pantry',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          // FloatingActionButton(onPressed: _loadRecipes, backgroundColor: Colors.deepOrange, child: const Icon(Icons.search)),
        ],
      ),
    );
  }

  void _loadRecipes() {
    final recipeBloc = context.read<RecipeBloc>();
    
    if (_filterType == 'exact') {
      recipeBloc.add(LoadExactMatchRecipes(widget.userId));
    } else if (_filterType == 'max_missing') {
      recipeBloc.add(LoadRecipesWithMaxMissing(widget.userId, _maxMissingIngredients));
    } else {
      recipeBloc.add(LoadRecipesFromPantry(widget.userId, categoryFilter: _selectedCategory));
    }
  }

  void _showRecipeDetails(HybridRecipe hybridRecipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return RecipeDetailsBottomSheet(hybridRecipe: hybridRecipe);
      },
    );
  }

  Color _getMatchColor(int percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.lightGreen;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}

// Helper extension for string capitalization
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}