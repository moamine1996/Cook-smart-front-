// presentation/widgets/recipe_details_bottom_sheet.dart
import 'package:cook_smart/features/pantry/domain/entities/hybrid_recipe.dart';
import 'package:cook_smart/features/pantry/presentation/screens/recipe_suggestions_screen.dart';
import 'package:flutter/material.dart';

class RecipeDetailsBottomSheet extends StatelessWidget {
  final HybridRecipe hybridRecipe;

  const RecipeDetailsBottomSheet({
    super.key,
    required this.hybridRecipe,
  });

  @override
  Widget build(BuildContext context) {
    final recipe = hybridRecipe.recipe;
    final matchPercentage = (hybridRecipe.matchPercentage * 100).toInt();

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                flexibleSpace: FlexibleSpaceBar(
                  background: recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty
                      ? Image.network(
                          recipe.imageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.restaurant_menu,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                ),
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Match Percentage
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              recipe.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getMatchColor(matchPercentage),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '$matchPercentage% Match',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Recipe Info
                      Row(
                        children: [
                          if (recipe.category != null)
                            _buildInfoChip(
                              Icons.category,
                              recipe.category!.capitalize(),
                            ),
                          if (recipe.totalTime > 0)
                            _buildInfoChip(
                              Icons.timer,
                              '${recipe.totalTime} min',
                            ),
                          if (recipe.servings != null)
                            _buildInfoChip(
                              Icons.people,
                              '${recipe.servings} servings',
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Description
                      if (recipe.description != null)
                        Text(
                          recipe.description!,
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Matched Ingredients
                      _buildIngredientSection(
                        title: 'You Have (${hybridRecipe.matchedIngredients.length})',
                        ingredients: hybridRecipe.matchedIngredients,
                        color: Colors.green,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Missing Ingredients
                      if (hybridRecipe.missingIngredients.isNotEmpty)
                        _buildIngredientSection(
                          title: 'Missing (${hybridRecipe.missingIngredients.length})',
                          ingredients: hybridRecipe.missingIngredients,
                          color: Colors.orange,
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Instructions
                      if (recipe.instructions.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Instructions',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...recipe.instructions.asMap().entries.map((entry) {
                              final index = entry.key + 1;
                              final instruction = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.deepOrange,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$index',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        instruction,
                                        style: const TextStyle(height: 1.5),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientSection({
    required String title,
    required List<String> ingredients,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ingredients.map((ingredient) {
            return Chip(
              label: Text(ingredient),
              backgroundColor: color.withOpacity(0.1),
              labelStyle: TextStyle(color: color),
              side: BorderSide(color: color.withOpacity(0.3)),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getMatchColor(int percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.lightGreen;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}